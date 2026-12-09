/// Runs an App Attest operation and throws `AttestError.timedOut` if it doesn't finish in time
///
/// DeviceCheck completion handlers can stall indefinitely when the system daemon gets stuck,
/// and checked continuations ignore cancellation, so the timeout resumes the caller directly
nonisolated func withAttestTimeout<T: Sendable>(
    _ duration: Duration,
    operation: @escaping @Sendable () async throws -> T
) async throws -> T {
    let box = AttestContinuationBox<T>()
    
    return try await withCheckedThrowingContinuation { continuation in
        box.store(continuation)
        
        let work = Task {
            do {
                let value = try await operation()
                box.take()?.resume(returning: value)
            } catch {
                box.take()?.resume(throwing: error)
            }
        }
        
        Task {
            try? await Task.sleep(for: duration)
            
            guard let continuation = box.take() else { return }
            work.cancel()
            continuation.resume(throwing: AttestError.timedOut)
        }
    }
}
