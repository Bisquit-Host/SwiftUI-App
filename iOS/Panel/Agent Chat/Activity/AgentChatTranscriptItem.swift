enum AgentChatTranscriptItem: Identifiable, Hashable {
    case message(AgentChatMessage)
    case activity([AgentChatActivity], isLive: Bool)
    
    var id: String {
        switch self {
        case .message(let message): message.id
        case .activity(let items, _): "activity-\(items.first?.id ?? "")"
        }
    }
}
