import ScrechKit

struct ConsoleView: View {
    @Environment(ConsoleVM.self) private var vm
    @Environment(PanelVM.self) private var panelVM
    
    var body: some View {
        ScrollView {
            ScrollViewReader { proxy in
                VStack(alignment: .leading) {
                    ForEach(panelVM.searchedMessages.indices, id: \.self) { index in
                        let message = panelVM.searchedMessages[index]
                        
                        ConsoleMessage(message, index: index)
                    }
                }
                .padding(.bottom, 10)
                .textSelection(.enabled)
                .task {
                    try? await Task.sleep(for: .seconds(1))
                    
                    if let _ = panelVM.searchedMessages.last {
                        withAnimation {
                            proxy.scrollTo(panelVM.searchedMessages.count - 1, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: panelVM.isConsoleLoading) { _, isLoading in
                    guard !isLoading, panelVM.searchedMessages.isEmpty == false else { return }
                    
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    
                    withTransaction(transaction) {
                        proxy.scrollTo(panelVM.searchedMessages.count - 1, anchor: .bottom)
                    }
                }
                .onChange(of: panelVM.searchedMessages) {
                    if vm.lastMessageIndex == panelVM.searchedMessages.count - 2 {
                        withAnimation {
                            proxy.scrollTo(panelVM.searchedMessages.count - 1, anchor: .bottom)
                        }
                    }
                }
            }
        }
        .environment(vm)
        .environment(panelVM)
        .ignoresSafeArea(.keyboard)
    }
}

#Preview {
    ConsoleView()
        .darkSchemePreferred()
        .environment(PanelVM(""))
        .environment(ConsoleVM(""))
}
