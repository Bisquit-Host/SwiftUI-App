import Calagopus

struct ConsoleCommandSnippet: Identifiable, Hashable {
    let id: String
    let name: String
    let command: String
    let created: String?
    let createdDate: Date?
    let username: String?
    let avatar: String?
    
    init?(_ json: CalagopusJSON) {
        guard
            let object = json.objectValue,
            object["event"]?.stringValue == "server:console.command",
            let command = object["data"]?.objectValue?["command"]?.stringValue,
            command.isEmpty == false
        else {
            return nil
        }
        
        let user = object["user"]?.objectValue
        let username = user?["username"]?.stringValue
        let created = object["created"]?.stringValue
        
        self.id = [created, username, command].compactMap(\.self).joined(separator: "|")
        self.name = username ?? "Console Command"
        self.command = command
        self.created = created
        self.createdDate = created.flatMap(Self.date)
        self.username = username
        self.avatar = user?["avatar"]?.stringValue
    }
    
    private static func date(from string: String) -> Date? {
        let fractional = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        
        return (try? fractional.parse(string)) ?? (try? Date.ISO8601FormatStyle().parse(string))
    }
    
    static func snippets(from json: CalagopusJSON) -> [ConsoleCommandSnippet] {
        let object = json.objectValue ?? [:]
        let data = object["activities"]?.objectValue?["data"]?.arrayValue ?? []
        
        return data.compactMap(ConsoleCommandSnippet.init)
    }
}
