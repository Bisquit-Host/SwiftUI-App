import ScrechKit
import Calagopus

struct FileMoveSheet: View {
    @EnvironmentObject private var vm: FileTabVM
    @Environment(\.dismiss) private var dismiss
    
    @State private var navPath: [String] = []
    @State private var isMoving = false
    
    private let id, source: String
    private let item: CalagopusFileMoveItem
    
    init(_ id: String, file: CalagopusFileEntry, from source: String) {
        self.id = id
        self.source = source
        self.item = CalagopusFileMoveItem(name: file.name, isDirectory: file.directory)
    }
    
    private var target: String {
        navPath.last ?? "/"
    }
    
    private var canMove: Bool {
        !isMoving && CalagopusFileMove.canMove([item], from: source, to: target)
    }
    
    var body: some View {
        NavigationStack(path: $navPath) {
            FileMoveDestinationView(id, path: "/", item: item, from: source)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark") {
                            dismiss()
                        }
                    }
                }
                .navigationDestination(for: String.self) {
                    FileMoveDestinationView(id, path: $0, item: item, from: source)
                }
        }
        .safeAreaInset(edge: .bottom) {
            AsyncButton(action: move) {
                Text("Move here")
                    .frame(maxWidth: .infinity)
            }
#if os(visionOS)
            .buttonStyle(.borderedProminent)
#else
            .buttonStyle(.glassProminent)
#endif
            .controlSize(.large)
            .disabled(!canMove)
            .padding()
        }
        .interactiveDismissDisabled(isMoving)
    }
    
    private func move() async {
        isMoving = true
        defer {
            isMoving = false
        }
        
        if await vm.moveFiles([item.name], from: source, to: target) {
            dismiss()
        }
    }
}
