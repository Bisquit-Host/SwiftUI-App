import Foundation
import Calagopus
import UniformTypeIdentifiers

struct AgentChatMessageImage: Identifiable, Hashable {
    let id: String
    let name: String
    let mediaType: String
    let url: String
    let byteSize: Int

    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue,
              let id = object["id"]?.stringValue,
              let url = object["url"]?.stringValue else {
            return nil
        }

        self.id = id
        name = object["name"]?.stringValue ?? "Image"
        mediaType = object["mediaType"]?.stringValue ?? "image/jpeg"
        self.url = url
        byteSize = object["byteSize"]?.intValue ?? 0
    }

    var contentType: UTType {
        UTType(mimeType: mediaType) ?? .image
    }
    
    /// The attachment ID from the panel's attachment URL, which also holds the chat
    var chatID: String? {
        let components = url.split(separator: "/")
        
        guard let index = components.firstIndex(of: "chats"), components.indices.contains(index + 1) else {
            return nil
        }
        
        return String(components[index + 1])
    }
    
    func loadData(chat fallbackChatID: String?) async throws -> Data {
        guard let chat = chatID ?? fallbackChatID else {
            throw CalagopusError.invalidURL(url)
        }
        
        return try await CalagopusClientFactory.client().agentChatAttachment(chat: chat, attachment: id)
    }
}
