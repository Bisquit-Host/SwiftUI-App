import ScrechKit

struct AgentApprovalCodeLine: View {
    let line: AgentApprovalDiffLine
    
    private var sign: String {
        switch line.sign {
        case .context: " "
        case .removed: "-"
        case .added: "+"
        }
    }
    
    private var tint: Color? {
        switch line.sign {
        case .context: nil
        case .removed: .red
        case .added: .teal
        }
    }
    
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(sign)
                .foregroundStyle(tint ?? .secondary)
            
            Text(line.text.isEmpty ? " " : line.text)
                .foregroundStyle(tint ?? .primary)
                .fixedSize()
        }
        .caption()
        .monospaced()
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint?.opacity(0.15) ?? .clear)
    }
}
