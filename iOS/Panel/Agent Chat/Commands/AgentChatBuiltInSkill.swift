import Calagopus

/// A skill that ships with the agent
struct AgentChatBuiltInSkill: Hashable {
    let name: String
    let description: String
    
    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue,
              let name = object["name"]?.stringValue else {
            return nil
        }
        
        self.name = name
        description = object["description"]?.stringValue ?? ""
    }
}
