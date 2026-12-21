import ScrechKit

struct ConsoleView: View {
    @Environment(ConsoleVM.self) private var vm
    @Environment(PanelVM.self) private var panelVM
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                ForEach(panelVM.searchedMessages.indices, id: \.self) {
                    ConsoleMessage(panelVM.searchedMessages[$0])
                }
            }
            .padding(.bottom, 10)
            .textSelection(.enabled)
        }
        .consoleAutoScroll()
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
