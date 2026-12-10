import Foundation
import OSLog

nonisolated enum FileShareCache {
    static let rootURL = URL.cachesDirectory.appending(path: "Shared Files", directoryHint: .isDirectory)

    /// Downloads a remote file into its own temporary folder. The folder is deleted once the returned `SharedFile` is released
    static func localFile(from remoteURLString: String, name: String) async -> SharedFile? {
        guard let remoteURL = URL(string: remoteURLString) else {
            Logger().error("Invalid URL: \(remoteURLString)")
            return nil
        }

        let shareDirectoryURL = rootURL.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        let destinationURL = shareDirectoryURL.appending(path: name)

        do {
            try FileManager.default.createDirectory(at: shareDirectoryURL, withIntermediateDirectories: true)
            let (location, _) = try await URLSession.shared.download(from: remoteURL)
            try FileManager.default.moveItem(at: location, to: destinationURL)
            return SharedFile(destinationURL)
        } catch {
            Logger().error("Error during file download: \(error)")
            remove(destinationURL)
            return nil
        }
    }

    /// Deletes the temporary folder that holds `fileURL`
    static func remove(_ fileURL: URL) {
        let directoryURL = fileURL.deletingLastPathComponent().standardizedFileURL

        guard directoryURL.deletingLastPathComponent().path == rootURL.standardizedFileURL.path else {
            Logger().error("Refused to remove a file outside of the share cache: \(fileURL)")
            return
        }

        do {
            try FileManager.default.removeItem(at: directoryURL)
        } catch CocoaError.fileNoSuchFile {
            return
        } catch {
            Logger().error("Failed to remove shared file: \(error)")
        }
    }

    /// Deletes files left behind by previews that never closed, e.g. after a crash
    static func clearLeftovers() {
        guard FileManager.default.fileExists(atPath: rootURL.path) else { return }

        // Move the folder aside first so new downloads never race with the deletion
        let trashURL = URL.cachesDirectory.appending(path: "Shared Files Trash \(UUID().uuidString)", directoryHint: .isDirectory)

        do {
            try FileManager.default.moveItem(at: rootURL, to: trashURL)
        } catch {
            Logger().error("Failed to move share cache aside: \(error)")
            return
        }

        Task.detached(priority: .background) {
            do {
                try FileManager.default.removeItem(at: trashURL)
            } catch {
                Logger().error("Failed to clear share cache: \(error)")
            }
        }
    }
}
