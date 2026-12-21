import ScrechKit

struct ConsoleMessengerView: View {
    @Environment(PanelVM.self) private var panelVM
    
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(panelVM.searchedMessages.indices, id: \.self) {
                    ConsoleMessengerMessage(panelVM.searchedMessages[$0])
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .textSelection(.enabled)
        }
        .consoleAutoScroll()
        .ignoresSafeArea(.keyboard)
    }
}

#Preview {
    ConsoleMessengerView()
        .darkSchemePreferred()
        .environment(PanelVM(""))
        .environment(ConsoleVM(""))
}
