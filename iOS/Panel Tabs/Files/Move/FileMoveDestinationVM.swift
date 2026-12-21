import ScrechKit
import Calagopus

@Observable
final class FileMoveDestinationVM {
    private(set) var folders: [CalagopusFileEntry] = []
    private(set) var isLoading = false
    
    func fetchFolders(_ id: String, at path: String) async {
        isLoading = true
        defer {
            isLoading = false
        }
        
        do {
            let directory = CalagopusFileMove.normalizedDirectory(path)
            let response = try await CalagopusNet.client().files(server: id, directory: directory)
            
            folders = response.entries.data
                .filter { $0.directory && !(directory == "/" && $0.name == ".backups") }
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        } catch {
            SystemAlert.error(error)
        }
    }
}
