import ScrechKit

struct AgentChatOpenAIConnectionRow: View {
    @Environment(AgentChatVM.self) private var vm
    
    let connection: AgentChatOpenAIConnection
    
    private var isActive: Bool {
        vm.provider == .openAICompatible && vm.openAIActiveConnection == connection.id
    }
    
    private var subtitle: String {
        [connection.model.isEmpty ? nil : connection.model, URL(string: connection.baseURL)?.host()]
            .compactMap(\.self)
            .joined(separator: " · ")
    }
    
    var body: some View {
        AsyncButton {
            _ = await vm.updateOpenAIConnection(.use(id: connection.id), selectProvider: true)
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(connection.displayName)
                        .foregroundStyle(.foreground)
                    
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .footnote()
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                if isActive {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(.rect)
        }
        .disabled(vm.preferencesLocked || isActive)
    }
}
