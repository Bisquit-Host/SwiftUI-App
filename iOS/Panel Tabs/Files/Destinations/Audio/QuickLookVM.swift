import Foundation
import Calagopus

@Observable
final class QuickLookVM {
    var fileURL: URL? = nil
    
    @ObservationIgnored private var sharedFile: SharedFile?
    
    func fetchDownloadURL(_ id: String, file: String, at path: String) async {
        do {
            let url = try await CalagopusNet.client().fileDownloadURL(server: id, path: path + "/" + file)
            let sharedFile = await FileShareCache.localFile(from: url, name: file)
            
            self.sharedFile = sharedFile
            fileURL = sharedFile?.url
        } catch {
            SystemAlert.error(error)
        }
    }
}
