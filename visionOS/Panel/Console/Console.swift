import ScrechKit

struct Console: View {
    @Environment(PanelVM.self) private var panelVM
    @Environment(\.openWindow) private var openWindow
    
    private var vm: ConsoleVM
    private let id: String
    
    init(_ id: String) {
        self.id = id
        vm = ConsoleVM(id)
    }
    
    @State private var fontDesign: Font.Design = .monospaced
    
    //    private let fontSizes = [8, 10, 12, 14]
    //    private let fontDesigns: [Font.Design] = [
    //        .default,
    //        .monospaced,
    //        .rounded,
    //        .serif
    //    ]
    
    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading) {
                    ForEach(panelVM.searchedMessages.indices, id: \.self) {
                        Text(panelVM.searchedMessages[$0])
                            .fontDesign(fontDesign)
                            .fontSize(vm.fontSize)
                            .multilineTextAlignment(.leading)
                    }
                }
                .padding(.bottom, 10)
                .textSelection(.enabled)
            }
            .consoleAutoScroll()
            .scrollIndicators(.never)
            .toolbar {
                Button("Open in a separate window", systemImage: "macwindow.on.rectangle") {
                    openWindow(id: "console")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom)
        .padding(.horizontal)
        .opacity(panelVM.isConsoleLoading ? 0 : 1)
        .overlay {
            let isEmpty = panelVM.messages.isEmpty
            
            ZStack {
                ProgressView()
                    .opacity(panelVM.isConsoleLoading ? 1 : 0)
                
                ConsoleEmptyView()
                    .opacity(isEmpty && !panelVM.isConsoleLoading ? 1 : 0)
                    .allowsHitTesting(isEmpty && !panelVM.isConsoleLoading)
            }
        }
    }
}

#Preview {
    Console("")
        .padding()
        .glassBackgroundEffect()
        .environment(PanelVM(""))
}
