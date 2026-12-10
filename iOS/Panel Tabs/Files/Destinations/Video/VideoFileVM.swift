import SwiftUI
import Calagopus

@Observable
final class VideoFileVM {
    private let id, root, name: String
    
    init(_ id: String, root: String, name: String) {
        self.id = id
        self.root = root
        self.name = name
    }
    
    var isSensitive = false
    var localVideoURL: URL?
    
    @ObservationIgnored private var sharedFile: SharedFile?
    
    func fetchVideoURL(_ name: String, root: String) async {
        do {
            let url = try await CalagopusNet.client().fileDownloadURL(server: id, path: root + "/" + name)
            
            guard let sharedFile = await FileShareCache.localFile(from: url, name: name) else {
                return
            }
            
            await loadAndCheckVideo(sharedFile)
        } catch {
            SystemAlert.error(error)
        }
    }
    
    private func loadAndCheckVideo(_ sharedFile: SharedFile) async {
        let fileURL = sharedFile.url
        
#if !os(watchOS)
        await SensitivityAnalyzer().checkVideo(fileURL) { blur in
            self.isSensitive = blur
            self.sharedFile = sharedFile
            
            withAnimation {
                self.localVideoURL = fileURL
            }
        }
#else
        self.sharedFile = sharedFile
        localVideoURL = fileURL
#endif
    }
}
