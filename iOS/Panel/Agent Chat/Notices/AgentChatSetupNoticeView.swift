import ScrechKit

/// Shown instead of the chat while the selected provider can't answer yet
struct AgentChatSetupNoticeView: View {
    @Environment(AgentChatVM.self) private var vm
    
    private var title: LocalizedStringKey {
        vm.provider == .builtIn ? "Included model unavailable" : "API key missing"
    }
    
    private var detail: String {
        guard vm.provider == .builtIn else {
            return String(localized: "Add your OpenAI-compatible API key in settings before sending messages")
        }
        
        guard vm.sponsoredMinMemoryMB > 0 else {
            return String(localized: "The included model is for users who own a server. Connect Codex or your own API key in settings")
        }
        
        let memory = Measurement(value: Double(vm.sponsoredMinMemoryMB), unit: UnitInformationStorage.mebibytes)
            .formatted(.byteCount(style: .memory))
        
        return String(localized: "The included model is for users who own a server with at least \(memory) of RAM. Connect Codex or your own API key in settings")
    }
    
    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: vm.provider == .builtIn ? "lock" : "key")
        } description: {
            Text(detail)
        } actions: {
            Button("Open settings", systemImage: "gear") {
                vm.settingsPresented = true
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
