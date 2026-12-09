import Synchronization

/// Hands out a continuation once, so whichever of the work and the timeout finishes first resumes it
nonisolated final class AttestContinuationBox<T: Sendable>: Sendable {
    private let continuation = Mutex<CheckedContinuation<T, Error>?>(nil)
    
    func store(_ continuation: CheckedContinuation<T, Error>) {
        self.continuation.withLock { $0 = continuation }
    }
    
    func take() -> CheckedContinuation<T, Error>? {
        continuation.withLock { $0.take() }
    }
}
