import ScrechKit

struct AgentApprovalArgumentLabel: View {
    let key: String
    
    /// `replaceAll` → `replace all`
    private var title: String {
        var result = ""
        
        for character in key {
            if character.isUppercase, !result.isEmpty {
                result.append(" ")
            }
            
            result.append(character == "_" ? " " : Character(character.lowercased()))
        }
        
        return result
    }
    
    var body: some View {
        Text(title)
            .caption()
            .foregroundStyle(.secondary)
    }
}
