import ScrechKit

struct FolderFile: View {
    @StateObject private var vm: FileTabVM
    @Environment(\.dismissSearch) private var dismissSearch
    @Environment(\.panelToolbarButtonsVisible) private var toolbarButtonsVisible
    
    @State private var agentChatPresented = false
    
    private let id, path: String
    
    init(_ id: String, path: String = "") {
        self.id = id
        self.path = path
        _vm = StateObject(wrappedValue: FileTabVM(id))
    }
    
    private var canWrite: Bool {
        vm.isWritable && !path.hasPrefix("/.backups/")
    }
    
    var body: some View {
        List {
            Section {
                if vm.isUploading {
                    UploadProgress()
                }
            }
            
            Section {
                ForEach(vm.filteredFiles) { file in
                    FileView(id, file: file, at: path)
                        .swipeActions {
                            if canWrite {
                                AsyncButton("Delete", systemImage: "trash", role: .destructive) {
                                    await vm.deleteFile(file.name, at: path)
                                }
                                .labelStyle(.iconOnly)
                            }
                        }
                }
            } header: {
                FileListHeader(path)
            }
        }
        .navigationTitle("Files")
        .toolbar {
            if !vm.files.isEmpty && toolbarButtonsVisible {
                DefaultToolbarItem(kind: .search, placement: .bottomBar)
            }
            
            AgentChatToolbarItems()
            
            if canWrite {
                PanelToolbarItem(placement: .topBarTrailing) {
                    UploadMenu(path)
                }
            }
        }
        .searchableIf(!vm.files.isEmpty/* && !alertNewFolder*/, text: $vm.searchField)
        .hapticOn(vm.deleteSuccessHapticTrigger, as: .success)
        .hapticOn(vm.moveSuccessHapticTrigger, as: .success)
        .environmentObject(vm)
        .safariCover($vm.showSafari, url: vm.downloadURL)
        .fullScreenCover($agentChatPresented) {
            NavigationStack {
                AgentChatView(serverId: id)
            }
        }
        .environment(\.agentChatPresented, $agentChatPresented)
        .task {
            vm.path = path
        }
        .refreshableTask {
            await vm.fetchFiles(path)
        }
        .overlay {
            if vm.isLoadingFiles && vm.files.isEmpty {
                ProgressView()
            } else if vm.files.isEmpty {
                ContentUnavailableView("No files yet", systemImage: "folder")
            }
        }
    }
}

#Preview {
    FolderFile("")
        .darkSchemePreferred()
}
