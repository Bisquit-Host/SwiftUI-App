import ScrechKit

struct AgentApprovalCodeBlock: View {
    let lines: [AgentApprovalDiffLine]
    
    @State private var isExpanded = false
    
    private static let previewLineCount = 10
    
    private var visibleLines: [AgentApprovalDiffLine] {
        isExpanded ? lines : Array(lines.prefix(Self.previewLineCount))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(.horizontal) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(visibleLines.enumerated(), id: \.offset) {
                        AgentApprovalCodeLine(line: $0.element)
                    }
                }
                .padding(.vertical, 6)
            }
            .scrollIndicators(.hidden)
            
            if lines.count > Self.previewLineCount {
                Button(isExpanded ? "Show less" : "Show all \(lines.count) lines") {
                    isExpanded.toggle()
                }
                .caption()
                .foregroundStyle(.secondary)
                .padding(8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.25), in: .rect(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(.white.opacity(0.08))
        }
    }
}
