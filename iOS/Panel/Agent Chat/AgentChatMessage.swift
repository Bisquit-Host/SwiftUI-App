import Foundation
import Calagopus

struct AgentChatMessage: Identifiable, Hashable {
    let id: String
    let order: Int
    let role: String
    let images: [AgentChatMessageImage]
    var content: String
    var targetContent: String
    
    var isUser: Bool {
        role == "user"
    }
    
    var isFullyRevealed: Bool {
        content == targetContent
    }
    
    var markdownContent: AttributedString {
        AgentChatMarkdown.render(content)
    }
    
    /// A user message shown right away while it is being sent
    init(localUserMessage content: String, order: Int) {
        id = "local-\(UUID().uuidString)"
        self.order = order
        role = "user"
        images = []
        self.content = content
        targetContent = content
    }
    
    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue else { return nil }
        
        let parsedOrder = object["order"]?.intValue ?? 0
        let parsedRole = object["role"]?.stringValue ?? "assistant"
        let parsedContent = object["content"]?.stringValue ?? ""
        
        id = object["id"]?.stringValue ?? "\(parsedRole)-\(parsedOrder)"
        order = parsedOrder
        role = parsedRole
        images = object["images"]?.arrayValue?.compactMap(AgentChatMessageImage.init) ?? []
        content = parsedContent
        targetContent = parsedContent
    }
}
