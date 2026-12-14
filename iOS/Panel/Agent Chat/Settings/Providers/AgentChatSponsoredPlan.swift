import Calagopus

struct AgentChatSponsoredPlan: Hashable {
    let tier: String
    let name: String
    
    init?(_ json: CalagopusJSON?) {
        guard let object = json?.objectValue else { return nil }
        
        tier = object["tier"]?.stringValue ?? ""
        name = object["name"]?.stringValue ?? tier
    }
}
