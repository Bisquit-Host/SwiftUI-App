struct AgentChatApprovalRequest: Encodable {
    let approved: Bool
    
    /// Feedback shown to the agent when the call is rejected
    let message: String?
}
