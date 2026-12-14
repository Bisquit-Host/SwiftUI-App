/// Something the composer runs when the message is its token, such as `/compact` or `$backup`
///
/// Commands without an action are skills, whose token is sent to the agent as written
struct AgentChatCommand: Identifiable, Hashable {
    let token: String
    let description: String
    let systemImage: String
    let action: AgentChatCommandAction?
    
    var id: String { token }
}
