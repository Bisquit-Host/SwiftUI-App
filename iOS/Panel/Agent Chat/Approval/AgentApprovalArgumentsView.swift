import ScrechKit
import Calagopus

struct AgentApprovalArgumentsView: View {
    let approval: AgentPendingApproval
    
    private static let blockFields: Set<String> = ["content", "command", "find", "replace"]
    
    private var entries: [(key: String, value: CalagopusJSON)] {
        approval.arguments.filter { key, value in
            guard key != "server" else { return false }
            
            // The summary already spells out short values like the target path
            if Self.blockFields.contains(key) {
                return true
            }
            
            if let string = value.stringValue, !string.isEmpty, approval.summary.contains(string) {
                return false
            }
            
            return true
        }
    }
    
    private var find: String? {
        approval.arguments.first { $0.key == "find" }?.value.stringValue
    }
    
    private var replace: String? {
        approval.arguments.first { $0.key == "replace" }?.value.stringValue
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(entries, id: \.key) { key, value in
                if let find, let replace, key == "find" {
                    AgentApprovalCodeBlock(lines: diffLines(find: find, replace: replace))
                } else if find != nil, replace != nil, key == "replace" {
                    EmptyView()
                } else if Self.blockFields.contains(key), let text = value.stringValue {
                    AgentApprovalCodeBlock(lines: AgentApprovalDiffLine.lines(text, sign: .context))
                } else if let values = value.arrayValue, values.count > 1 {
                    VStack(alignment: .leading, spacing: 4) {
                        AgentApprovalArgumentLabel(key: key)
                        
                        AgentApprovalCodeBlock(lines: values.map { AgentApprovalDiffLine(sign: .context, text: $0.displayText) })
                    }
                } else {
                    HStack(alignment: .firstTextBaseline) {
                        AgentApprovalArgumentLabel(key: key)
                        
                        Text(value.displayText)
                            .caption()
                            .monospaced()
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }
    
    private func diffLines(find: String, replace: String) -> [AgentApprovalDiffLine] {
        var lines: [AgentApprovalDiffLine] = []
        
        if let before = approval.contextBefore, !before.isEmpty {
            lines += AgentApprovalDiffLine.lines(before, sign: .context)
        }
        
        lines += AgentApprovalDiffLine.lines(find, sign: .removed)
        lines += AgentApprovalDiffLine.lines(replace, sign: .added)
        
        if let after = approval.contextAfter, !after.isEmpty {
            lines += AgentApprovalDiffLine.lines(after, sign: .context)
        }
        
        return lines
    }
}
