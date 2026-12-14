import Foundation
import Calagopus

/// A saved OpenAI-compatible endpoint; its API key stays on the panel
struct AgentChatOpenAIConnection: Identifiable, Hashable {
    let id: String
    let name: String
    let baseURL: String
    let model: String
    
    var displayName: String {
        if !name.isEmpty {
            return name
        }
        
        if let host = URL(string: baseURL)?.host() {
            return host
        }
        
        return String(localized: "Default endpoint")
    }
    
    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue,
              let id = object["uuid"]?.stringValue else {
            return nil
        }
        
        self.id = id
        name = object["name"]?.stringValue ?? ""
        baseURL = object["baseUrl"]?.stringValue ?? ""
        model = object["model"]?.stringValue ?? ""
    }
}
