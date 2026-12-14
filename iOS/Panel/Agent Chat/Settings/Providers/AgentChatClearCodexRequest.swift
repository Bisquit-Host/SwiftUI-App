struct AgentChatClearCodexRequest: Encodable {
    let clearCodexCredentials = true
    
    private enum CodingKeys: String, CodingKey {
        case clearCodexCredentials = "clear_codex_credentials"
    }
}
