import Foundation
import Calagopus

/// A saved prompt that runs when its name is typed as `$name` or `/skill:name`
struct AgentChatSkill: Identifiable, Hashable, Encodable {
    var id = UUID()
    var name = ""
    var description = ""
    var instructions = ""
    var modelInvocable = true
    
    var needsDescription: Bool {
        modelInvocable && description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    init() {}
    
    init?(_ json: CalagopusJSON) {
        guard let object = json.objectValue,
              let name = object["name"]?.stringValue else {
            return nil
        }
        
        self.name = name
        description = object["description"]?.stringValue ?? ""
        instructions = object["instructions"]?.stringValue ?? ""
        modelInvocable = object["modelInvocable"]?.boolValue ?? false
    }
    
    // Identity only keeps list rows stable, so it is left out of comparisons
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name == rhs.name
        && lhs.description == rhs.description
        && lhs.instructions == rhs.instructions
        && lhs.modelInvocable == rhs.modelInvocable
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(description)
        hasher.combine(instructions)
        hasher.combine(modelInvocable)
    }
    
    private enum CodingKeys: String, CodingKey {
        case name, description, instructions
        case modelInvocable = "model_invocable"
    }
}
