import Foundation
import Calagopus

struct AgentChatActivity: Identifiable, Hashable {
    let id: String
    let order: Int
    let kind: String
    let status: AgentChatActivityStatus
    let title: String
    let detail: String
    
    /// The server named by a leading `[server]` in the detail
    let server: String?
    
    /// The detail without the server prefix and a repeated title
    let remainder: String
    
    /// Marks the start of a turn and is never shown
    var isInstructionMarker: Bool {
        kind == "system" && title == "Instruction received"
    }
    
    // Categories depend on the untranslated tool titles from the panel
    var category: AgentChatActivityCategory {
        guard kind == "tool" else { return .other }
        
        if title == "Web search" {
            return .search
        }
        
        if Self.editTitles.contains(title) {
            return .edit
        }
        
        if Self.commandTitles.contains(title) {
            return .command
        }
        
        if ["Read", "List", "Get", "Search", "Query"].contains(where: { title.hasPrefix("\($0) ") || title == $0 }) {
            return .read
        }
        
        return .other
    }
    
    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue,
              let id = object["id"]?.stringValue else {
            return nil
        }
        
        self.id = id
        order = object["order"]?.intValue ?? 0
        kind = object["kind"]?.stringValue ?? "system"
        status = AgentChatActivityStatus(rawValue: object["status"]?.stringValue ?? "") ?? .info
        title = object["title"]?.stringValue ?? ""
        detail = object["detail"]?.stringValue ?? ""
        
        let parsed = Self.parse(detail: detail, title: title)
        server = parsed.server
        remainder = parsed.remainder
    }
    
    private static func parse(detail: String, title: String) -> (server: String?, remainder: String) {
        var server: String?
        var remainder = detail
        
        if detail.hasPrefix("["), let closing = detail.firstIndex(of: "]") {
            server = String(detail[detail.index(after: detail.startIndex)..<closing])
            remainder = detail[detail.index(after: closing)...].trimmingCharacters(in: .whitespaces)
        }
        
        let lowercasedTitle = title.trimmingCharacters(in: .whitespaces).lowercased()
        
        if !lowercasedTitle.isEmpty, remainder.lowercased().hasPrefix(lowercasedTitle) {
            remainder = String(remainder.dropFirst(lowercasedTitle.count)).trimmingCharacters(in: .whitespaces)
        }
        
        return (server, remainder)
    }
    
    private static let editTitles: Set<String> = [
        "Write file", "Patch file", "Rename path", "Delete paths", "Create directory", "Copy path", "Copy paths",
        "Compress paths", "Decompress file", "Change file mode", "Pull file from URL", "Restore file revision"
    ]
    
    private static let commandTitles: Set<String> = ["Send console command", "Power action"]
}
