import Calagopus

struct AgentPendingApproval: Hashable {
    let toolName: String
    let toolTitle: String
    let summary: String
    let server: String?
    let arguments: [(key: String, value: CalagopusJSON)]
    let contextBefore: String?
    let contextAfter: String?
    let questions: [AgentQuestion]
    
    /// The summary without its leading `[server]`, which is shown separately
    var displaySummary: String {
        guard let server, summary.hasPrefix("[\(server)]") else {
            return summary
        }
        
        return summary.dropFirst(server.count + 2).trimmingCharacters(in: .whitespaces)
    }
    
    init?(_ json: CalagopusJSON?) {
        guard let object = json?.objectValue else { return nil }
        
        toolName = object["toolName"]?.stringValue ?? "Tool"
        toolTitle = object["toolTitle"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } ?? Self.humanize(toolName)
        summary = object["summary"]?.stringValue ?? ""
        server = object["server"]?.stringValue
        contextBefore = object["contextBefore"]?.stringValue
        contextAfter = object["contextAfter"]?.stringValue
        questions = object["questions"]?.arrayValue?.compactMap(AgentQuestion.init) ?? []
        
        // Keys are camel-cased by the client, so order them for a stable layout
        arguments = (object["arguments"]?.objectValue ?? [:])
            .sorted { $0.key < $1.key }
            .map { (key: $0.key, value: $0.value) }
    }
    
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.toolName == rhs.toolName
        && lhs.summary == rhs.summary
        && lhs.server == rhs.server
        && lhs.contextBefore == rhs.contextBefore
        && lhs.contextAfter == rhs.contextAfter
        && lhs.questions == rhs.questions
        && lhs.arguments.map(\.key) == rhs.arguments.map(\.key)
        && lhs.arguments.map(\.value) == rhs.arguments.map(\.value)
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(toolName)
        hasher.combine(summary)
        hasher.combine(server)
        hasher.combine(questions)
    }
    
    private static func humanize(_ name: String) -> String {
        let words = name.replacing("_", with: " ")
        return words.prefix(1).uppercased() + words.dropFirst()
    }
}
