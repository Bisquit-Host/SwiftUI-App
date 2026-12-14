struct AgentApprovalDiffLine: Hashable {
    enum Sign {
        case context, removed, added
    }
    
    let sign: Sign
    let text: String
    
    static func lines(_ text: String, sign: Sign) -> [Self] {
        text
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { Self(sign: sign, text: String($0)) }
    }
}
