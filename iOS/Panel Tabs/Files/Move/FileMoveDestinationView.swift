import ScrechKit
import Calagopus

struct FileMoveDestinationView: View {
    @State private var vm = FileMoveDestinationVM()
    
    private let id, path, source: String
    private let item: CalagopusFileMoveItem
    
    init(_ id: String, path: String, item: CalagopusFileMoveItem, from source: String) {
        self.id = id
        self.path = path
        self.item = item
        self.source = source
    }
    
    private var title: String {
        let name = (path as NSString).lastPathComponent
        return name.isEmpty || name == "/" ? String(localized: "Files") : name
    }
    
    var body: some View {
        List {
            Section {
                ForEach(vm.folders) { folder in
                    let folderPath = CalagopusFileMove.path(folder.name, in: path)
                    
                    NavigationLink(value: folderPath) {
                        Label(folder.name, systemImage: "folder")
                    }
                    .disabled(isMovedFolder(folderPath))
                }
            } header: {
                Text(CalagopusFileMove.normalizedDirectory(path))
                    .lineLimit(1)
                    .truncationMode(.head)
            }
        }
        .navigationTitle(title)
        .toolbarTitleDisplayMode(.inline)
        .overlay {
            if vm.isLoading && vm.folders.isEmpty {
                ProgressView()
            } else if vm.folders.isEmpty {
                ContentUnavailableView("No folders", systemImage: "folder")
            }
        }
        .refreshableTask {
            await vm.fetchFolders(id, at: path)
        }
    }
    
    private func isMovedFolder(_ folderPath: String) -> Bool {
        item.isDirectory && folderPath == CalagopusFileMove.path(item.name, in: source)
    }
}
