import ScrechKit

struct AgentChatActivityRow: View {
    let activity: AgentChatActivity
    var isInProgress = false
    
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Group {
                if isInProgress {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Circle()
                        .fill(activity.status.color)
                        .frame(width: 7, height: 7)
                }
            }
            .frame(width: 14, height: 14)
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(activity.title)
                        .subheadline()
                        .foregroundStyle(activity.status == .error ? .red : .primary)
                    
                    if let label = activity.status.label {
                        Text(label)
                            .caption()
                            .foregroundStyle(activity.status.color)
                    }
                    
                    if let server = activity.server {
                        Text(server)
                            .caption2()
                            .monospaced()
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                }
                
                if !activity.remainder.isEmpty, activity.status != .error {
                    Text(AgentChatInlineCode.attributed(activity.remainder))
                        .caption()
                        .secondary()
                        .lineLimit(3)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AgentChatActivityRow(activity: AgentChatActivity(.object([
        "id": .string("1"),
        "kind": .string("tool"),
        "status": .string("completed"),
        "title": .string("Read file"),
        "detail": .string("[Survival] Read file `server.properties`")
    ]))!)
    .padding()
    .darkSchemePreferred()
}
