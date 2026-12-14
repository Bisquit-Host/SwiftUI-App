struct AgentChatConnectionRequest: Encodable {
    let provider: String?
    let openaiConnection: AgentChatOpenAIConnectionChange
    
    private enum CodingKeys: String, CodingKey {
        case provider
        case openaiConnection = "openai_connection"
    }
}
