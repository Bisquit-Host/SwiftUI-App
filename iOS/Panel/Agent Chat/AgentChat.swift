import Calagopus

struct AgentChat: Identifiable {
    let id: String
    let title: String
    let phase: String
    let configured: Bool
    let provider: AgentChatProvider
    let codexModel: String
    let codexModelOptions: [String]
    let codexReasoningEffort: String
    let codexReasoningEffortOptions: [String]
    let fastMode: String
    let fastModeOptions: [String]
    let builtInModel: String
    let builtInReasoningEffort: String
    let builtInModelOptions: [AgentChatBuiltInModel]
    let webSearchEnabled: Bool
    let fullAccess: Bool
    let customInstructions: String
    let approvalPolicies: [AgentChatApprovalPolicy]
    let messages: [AgentChatMessage]
    let activity: [AgentChatActivity]
    let queuedMessages: [String]
    let pendingApproval: AgentPendingApproval?
    let skills: [AgentChatSkill]
    let builtInSkills: [AgentChatBuiltInSkill]
    let openAIConnections: [AgentChatOpenAIConnection]
    let openAIActiveConnection: String?
    let openAIModelDefault: String
    let openAIBaseURLDefault: String
    let codexConnected: Bool
    let codexIssue: AgentChatCodexIssue?
    let codexContextWindow: Int
    let codexContextWindowDefault: Int
    let codexContextWindowMax: Int
    let sponsoredAvailable: Bool
    let sponsoredEligible: Bool
    let sponsoredMinMemoryMB: Int
    let sponsoredDailyUsage: Double
    let sponsoredWeeklyUsage: Double
    let sponsoredPlan: AgentChatSponsoredPlan?
    let upgradeURL: URL?
    let webSearchAvailable: Bool
    let imagesSupported: Bool
    
    init(_ json: CalagopusJSON) {
        let object = json.objectValue ?? [:]
        let parsedMessages = object["messages"]?.arrayValue?.compactMap(AgentChatMessage.init) ?? []
        
        id = object["chatUuid"]?.stringValue ?? UUID().uuidString
        title = object["title"]?.stringValue ?? "Agent Chat"
        phase = object["phase"]?.stringValue ?? "idle"
        configured = object["configured"]?.boolValue ?? true
        provider = AgentChatProvider(rawValue: object["provider"]?.stringValue ?? "") ?? .codex
        let parsedCodexModel = object["codexModel"]?.stringValue ?? "gpt-5.6-sol"
        codexModel = parsedCodexModel
        codexModelOptions = object["codexModelOptions"]?.arrayValue?.compactMap(\.stringValue) ?? [codexModel]
        let parsedReasoningEffort = object["codexReasoningEffort"]?.stringValue ?? "medium"
        let parsedReasoningEffortOptions = object["codexReasoningEffortOptions"]?.arrayValue?.compactMap(\.stringValue) ?? []
        codexReasoningEffort = parsedReasoningEffort
        codexReasoningEffortOptions = parsedReasoningEffortOptions.isEmpty ? ["light", "medium", "high", "xhigh"] : parsedReasoningEffortOptions
        fastMode = object["codexFastMode"]?.boolValue == true ? "fast" : "standard"
        let fastModeModels = object["codexFastModeModels"]?.arrayValue?.compactMap(\.stringValue) ?? []
        fastModeOptions = fastModeModels.contains(codexModel) ? ["standard", "fast"] : ["standard"]
        let parsedBuiltInModels = object["sponsoredModelOptions"]?.arrayValue?.compactMap(AgentChatBuiltInModel.init) ?? []
        let parsedBuiltInModel = object["sponsoredModel"]?.stringValue ?? parsedBuiltInModels.first?.id ?? ""
        builtInModel = parsedBuiltInModel
        builtInModelOptions = parsedBuiltInModels
        let builtInReasoningEfforts = parsedBuiltInModels.first { $0.id == parsedBuiltInModel }?.reasoningEfforts ?? []
        builtInReasoningEffort = object["sponsoredReasoningEffort"]?.stringValue ?? builtInReasoningEfforts.first ?? ""
        webSearchEnabled = object["webSearchEnabled"]?.boolValue ?? true
        fullAccess = object["fullAccess"]?.boolValue ?? false
        customInstructions = object["customInstructions"]?.stringValue ?? ""
        approvalPolicies = object["approvalPolicies"]?.arrayValue?.compactMap(AgentChatApprovalPolicy.init) ?? []
        messages = parsedMessages.sorted { $0.order < $1.order }
        activity = (object["activity"]?.arrayValue?.compactMap(AgentChatActivity.init) ?? []).sorted { $0.order < $1.order }
        queuedMessages = object["queuedMessages"]?.arrayValue?.compactMap(\.stringValue) ?? []
        pendingApproval = AgentPendingApproval(object["pendingApproval"])
        skills = object["skills"]?.arrayValue?.compactMap(AgentChatSkill.init) ?? []
        builtInSkills = object["builtinSkills"]?.arrayValue?.compactMap(AgentChatBuiltInSkill.init) ?? []
        openAIConnections = object["openaiConnections"]?.arrayValue?.compactMap(AgentChatOpenAIConnection.init) ?? []
        openAIActiveConnection = object["openaiActiveConnection"]?.stringValue
        openAIModelDefault = object["openaiModelDefault"]?.stringValue ?? ""
        openAIBaseURLDefault = object["openaiBaseUrlDefault"]?.stringValue ?? ""
        codexConnected = object["codexConnected"]?.boolValue ?? configured
        codexIssue = AgentChatCodexIssue(rawValue: object["codexConnectionIssue"]?.stringValue ?? "")
        codexContextWindow = object["codexContextWindow"]?.intValue ?? 0
        codexContextWindowDefault = object["codexContextWindowDefault"]?.intValue ?? 0
        codexContextWindowMax = object["codexContextWindowMax"]?.intValue ?? 0
        sponsoredAvailable = object["sponsoredAvailable"]?.boolValue ?? !parsedBuiltInModels.isEmpty
        sponsoredEligible = object["sponsoredEligible"]?.boolValue ?? true
        sponsoredMinMemoryMB = object["sponsoredMinMemoryMb"]?.intValue ?? 0
        sponsoredDailyUsage = object["sponsoredDailyUsageFraction"]?.doubleValue ?? 0
        sponsoredWeeklyUsage = object["sponsoredWeeklyUsageFraction"]?.doubleValue ?? 0
        sponsoredPlan = AgentChatSponsoredPlan(object["sponsoredPlan"])
        upgradeURL = object["upgradeUrl"]?.stringValue.flatMap { $0.isEmpty ? nil : URL(string: $0) }
        webSearchAvailable = object["webSearchAvailable"]?.boolValue ?? true
        imagesSupported = object["imagesSupported"]?.boolValue ?? true
    }
}
