#if os(iOS)
import BackgroundTasks
import OSLog

/// Keeps uploads running after the app leaves the foreground using `BGContinuedProcessingTask`
@MainActor
final class UploadContinuedTask {
    private static let progressScale: Int64 = 1000
    private static let logger = Logger(subsystem: "host.bisquit.Bisquit-Host", category: "UploadContinuedTask")

    private let totalBytes: Int64
    private let fileCount: Int
    private var task: BGContinuedProcessingTask?
    private var completedBytes: Int64 = 0
    private var currentFileBytes: Int64 = 0
    private var currentFileProgress: Double = 0
    private var uploadedFiles = 0
    private var isFinished = false
    private var onExpire: (() -> Void)?

    init(totalBytes: Int64, fileCount: Int) {
        self.totalBytes = max(1, totalBytes)
        self.fileCount = fileCount
    }

    static func fileSize(_ url: URL) -> Int64 {
        let size = try? url.resourceValues(forKeys: [.fileSizeKey, .totalFileSizeKey])
        return Int64(size?.totalFileSize ?? size?.fileSize ?? 0)
    }

    /// Submits the continued processing request. Uploads keep running in the foreground if the system declines it
    func start(onExpire: @escaping () -> Void) {
        guard let bundleID = Bundle.main.bundleIdentifier else { return }

        self.onExpire = onExpire

        let identifier = "\(bundleID).file-upload.\(UUID().uuidString)"

        let registered = BGTaskScheduler.shared.register(forTaskWithIdentifier: identifier, using: .main) { [weak self] task in
            MainActor.assumeIsolated {
                guard let task = task as? BGContinuedProcessingTask else {
                    task.setTaskCompleted(success: false)
                    return
                }

                guard let self, !self.isFinished else {
                    task.setTaskCompleted(success: true)
                    return
                }

                self.attach(task)
            }
        }

        guard registered else {
            Self.logger.error("Unable to register continued processing task: \(identifier)")
            return
        }

        let request = BGContinuedProcessingTaskRequest(
            identifier: identifier,
            title: String(localized: "Uploading to Server"),
            subtitle: subtitle
        )
        request.strategy = .fail

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            Self.logger.error("Unable to submit continued processing task: \(error)")
        }
    }

    func beginFile(bytes: Int64) {
        currentFileBytes = bytes
        currentFileProgress = 0
        report()
    }

    func updateFileProgress(_ progress: Float) {
        currentFileProgress = min(max(Double(progress), 0), 1)
        report()
    }

    func completeFile(uploaded: Bool) {
        completedBytes += currentFileBytes
        currentFileBytes = 0
        currentFileProgress = 0

        if uploaded {
            uploadedFiles += 1
        }

        report()
    }

    func finish(success: Bool) {
        guard !isFinished else { return }

        isFinished = true
        onExpire = nil

        guard let task else { return }

        if success {
            task.progress.completedUnitCount = task.progress.totalUnitCount
        }

        task.expirationHandler = nil
        task.setTaskCompleted(success: success)
        self.task = nil
    }

    private var subtitle: String {
        String(localized: "\(uploadedFiles) of \(fileCount) objects • \(formattedBytes)")
    }

    private var formattedBytes: String {
        totalBytes.formatted(.byteCount(style: .file))
    }

    private func attach(_ task: BGContinuedProcessingTask) {
        self.task = task
        task.progress.totalUnitCount = Self.progressScale
        task.expirationHandler = Self.expirationHandler { [weak self] in
            self?.expire()
        }
        report()
    }

    private func expire() {
        guard !isFinished else { return }

        Self.logger.info("Continued upload task expired")

        let onExpire = onExpire
        finish(success: false)
        onExpire?()
    }

    private func report() {
        guard let task, !isFinished else { return }

        let sentBytes = Double(completedBytes) + Double(currentFileBytes) * currentFileProgress
        let fraction = min(sentBytes / Double(totalBytes), 1)

        task.progress.completedUnitCount = Int64(fraction * Double(Self.progressScale))
        task.updateTitle(task.title, subtitle: subtitle)
    }

    /// Built outside of the main actor so the system can call it from any queue
    nonisolated private static func expirationHandler(_ action: @escaping @MainActor @Sendable () -> Void) -> @Sendable () -> Void {
        {
            Task { @MainActor in
                action()
            }
        }
    }
}
#endif
