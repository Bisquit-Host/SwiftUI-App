import Foundation

/// A downloaded file in the share cache that is deleted from disk when the last reference is released
nonisolated final class SharedFile: Sendable {
    let url: URL

    init(_ url: URL) {
        self.url = url
    }

    deinit {
        FileShareCache.remove(url)
    }
}
