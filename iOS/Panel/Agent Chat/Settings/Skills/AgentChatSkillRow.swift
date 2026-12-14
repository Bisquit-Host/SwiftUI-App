import ScrechKit

struct AgentChatSkillRow: View {
    let skill: AgentChatSkill
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("$\(skill.name)")
                    .monospaced()
                
                if skill.modelInvocable {
                    Image(systemName: "sparkles")
                        .caption()
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Agent can use it")
                }
            }
            
            Text(skill.description.isEmpty ? skill.instructions : skill.description)
                .footnote()
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }
}
