import ScrechKit

struct AgentChatCodexIssueBanner: View {
    @Environment(AgentChatVM.self) private var vm
    
    let issue: AgentChatCodexIssue
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: issue == .authRequired ? "person.badge.key" : "exclamationmark.triangle")
                .foregroundStyle(.yellow)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(issue.title)
                    .subheadline()
                    .bold()
                
                Text(issue.detail)
                    .caption()
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: 0)
            
            if issue == .authRequired {
                Button("Settings", systemImage: "gear") {
                    vm.settingsPresented = true
                }
                .labelStyle(.iconOnly)
            }
        }
        .padding(12)
        // Glass keeps the banner legible while messages scroll beneath it
#if !os(visionOS)
        .glassEffect(.regular.tint(.yellow.opacity(0.12)), in: .rect(cornerRadius: 14))
#endif
        .padding(.horizontal)
    }
}
