import ScrechKit

struct AgentChatCommandRow: View {
    let command: AgentChatCommand
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: command.systemImage)
                .frame(width: 24)
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(command.token)
                    .bold()
                    .lineLimit(1)
                
                if !command.description.isEmpty {
                    Text(command.description)
                        .footnote()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}

#Preview {
    AgentChatCommandRow(command: AgentChatCommand(token: "/compact", description: "Summarize the conversation to free up context", systemImage: "arrow.down.right.and.arrow.up.left", action: .compact))
        .darkSchemePreferred()
}
