import Foundation

struct AgentChatPreferencesRequest: Encodable {
    let provider: String
    let codexModel: String?
    let codexReasoningEffort: String?
    let codexFastMode: Bool?
    let codexContextWindow: Int?
    let sponsoredModel: String?
    let sponsoredReasoningEffort: String?
    let webSearchEnabled: Bool
    let fullAccess: Bool
    let customInstructions: String
    let skills: [AgentChatSkill]
    let approvalPolicies: [AgentChatApprovalPolicy]

    init(
        provider: AgentChatProvider,
        codexModel: String,
        codexReasoningEffort: String,
        fastMode: String,
        codexContextWindow: Int,
        builtInModel: String,
        builtInReasoningEffort: String?,
        webSearchEnabled: Bool,
        fullAccess: Bool,
        customInstructions: String,
        skills: [AgentChatSkill],
        approvalPolicies: [AgentChatApprovalPolicy]
    ) {
        self.provider = provider.rawValue
        self.codexModel = provider == .codex ? codexModel : nil
        self.codexReasoningEffort = provider == .codex ? codexReasoningEffort : nil
        codexFastMode = provider == .codex ? fastMode == "fast" : nil
        self.codexContextWindow = provider == .codex && codexContextWindow > 0 ? codexContextWindow : nil
        sponsoredModel = provider == .builtIn && !builtInModel.isEmpty ? builtInModel : nil
        sponsoredReasoningEffort = provider == .builtIn ? builtInReasoningEffort : nil
        self.webSearchEnabled = webSearchEnabled
        self.fullAccess = fullAccess
        self.customInstructions = customInstructions
        self.skills = skills
        self.approvalPolicies = approvalPolicies
    }

    private enum CodingKeys: String, CodingKey {
        case provider, skills
        case codexModel = "codex_model"
        case codexReasoningEffort = "codex_reasoning_effort"
        case codexFastMode = "codex_fast_mode"
        case codexContextWindow = "codex_context_window"
        case sponsoredModel = "sponsored_model"
        case sponsoredReasoningEffort = "sponsored_reasoning_effort"
        case webSearchEnabled = "web_search_enabled"
        case fullAccess = "full_access"
        case customInstructions = "custom_instructions"
        case approvalPolicies = "approval_policies"
    }

    func jsonData() throws -> Data {
        try JSONEncoder().encode(self)
    }
}
