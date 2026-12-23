import ScrechKit
import QuickLooking

struct QuickLookFile: View {
    @State private var vm: QuickLookFileVM
    @EnvironmentObject private var fileVM: FileTabVM
    @Environment(\.dismiss) private var dismiss
    @Environment(\.panelToolbarButtonsVisible) private var toolbarButtonsVisible
    
    private let id, name, path: String
    
    init(_ id: String, name: String, at path: String) {
        self.id = id
        self.path = path
        self.name = name
        vm = QuickLookFileVM(id)
    }
    
    @State private var sheetMetadata = false
    @State private var alertDelete = false
    
    var body: some View {
        VStack {
            if let url = vm.fileURL {
                QuickLookView(url)
                    .transition(.opacity)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(name)
        .animation(.default, value: vm.fileURL)
        .blur(radius: vm.isSensitive ? 10 : 0)
        .overlay(alignment: .top) {
            if vm.provenance.hasAITag {
                ImageProvenanceBadges(vm.provenance)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: vm.provenance)
        .ignoresSafeArea(edges: .bottom)
        .sheet($sheetMetadata) {
            MetadataList(vm.metadata)
        }
        .task {
            await vm.getFileURL(name, at: path)
        }
        .overlay {
            if vm.isSensitive {
                SFButton("eye.slash") {
                    withAnimation {
                        vm.isSensitive = false
                    }
                }
                .title(.semibold)
                .padding()
                .background(.ultraThinMaterial, in: .rect(cornerRadius: 16))
            }
        }
        .toolbarTitleMenu {
            if toolbarButtonsVisible {
                Button("Metadata", systemImage: "tag") {
                    sheetMetadata = true
                }
                
                Section {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        alertDelete = true
                    }
                }
            }
        }
        .alert("Delete \(name)?", isPresented: $alertDelete) {
            AsyncButton("Delete", role: .destructive, action: deleteFile)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This file will be deleted permanently")
        }
        .toolbar {
            if let url = vm.fileURL {
                PanelToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: url)
                }
            }
        }
    }
    
    private func deleteFile() async {
        await fileVM.deleteFile(name, at: path) {
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        QuickLookFile("", name: "", at: "")
    }
    .darkSchemePreferred()
    .environmentObject(FileTabVM(""))
}
