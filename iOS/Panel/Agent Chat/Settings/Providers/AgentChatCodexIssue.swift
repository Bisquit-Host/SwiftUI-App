enum AgentChatCodexIssue: String {
    case authRequired = "auth_required", unavailable
    
    var title: String {
        switch self {
        case .authRequired: String(localized: "Codex sign-in required")
        case .unavailable: String(localized: "Codex connection could not be verified")
        }
    }
    
    var detail: String {
        switch self {
        case .authRequired: String(localized: "Your Codex sign-in expired or was rejected. Sign in again in agent settings")
        case .unavailable: String(localized: "Could not refresh the Codex model list. You can retry your message")
        }
    }
}
