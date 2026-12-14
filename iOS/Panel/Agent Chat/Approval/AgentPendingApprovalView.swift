import ScrechKit
import Calagopus

struct AgentPendingApprovalView: View {
    @Environment(AgentChatVM.self) private var vm
    
    let approval: AgentPendingApproval
    
    private var hasFeedback: Bool {
        !vm.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Label(approval.toolTitle, systemImage: "checkmark.shield")
                    .headline()
                
                Text("Needs approval")
                    .caption()
                    .foregroundStyle(.yellow)
                
                Spacer()
                
                if let server = approval.server {
                    Text(server)
                        .caption2()
                        .monospaced()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            
            if !approval.displaySummary.isEmpty {
                Text(AgentChatInlineCode.attributed(approval.displaySummary))
                    .subheadline()
                    .foregroundStyle(.secondary)
            }
            
            AgentApprovalArgumentsView(approval: approval)
            
            HStack {
                AsyncButton(hasFeedback ? "Reject with feedback" : "Reject", systemImage: "xmark", role: .destructive) {
                    await vm.resolveApproval(approved: false)
                }
                .secondary()
                
                Spacer()
                
                AsyncButton("Approve", systemImage: "checkmark") {
                    await vm.resolveApproval(approved: true)
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
            }
            .disabled(vm.isResolvingApproval)
            
            Text("Type in the message field to tell the agent what to do instead")
                .caption2()
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 14))
    }
}

#Preview {
    AgentPendingApprovalView(approval: AgentPendingApproval(.object([
        "toolName": .string("patch_file"),
        "summary": .string("[Survival] Patch server.properties"),
        "server": .string("Survival"),
        "arguments": .object([
            "path": .string("server.properties"),
            "find": .string("max-players=20"),
            "replace": .string("max-players=40")
        ]),
        "contextBefore": .string("motd=Hello"),
        "contextAfter": .string("pvp=true")
    ]))!)
    .padding()
    .darkSchemePreferred()
    .environment(AgentChatVM())
    .environmentObject(ValueStore())
}
