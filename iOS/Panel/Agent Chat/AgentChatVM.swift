import SwiftUI
import Calagopus
import PhotosUI
import OSLog

@Observable
final class AgentChatVM {
    private static let legacyCodexLoggedOutKey = "codexIntegrationLoggedOut"
    private static let lastChatIDKey = "agentChatLastChatID"
    
    @ObservationIgnored private let store = ValueStore()
    @ObservationIgnored private var typingTask: Task<Void, Never>?
    @ObservationIgnored private var preferencesUpdatePending = false
    
    private let serverId: String?
    private(set) var chatID: String? {
        didSet {
            // Remembered so the next visit reopens it, the same as the panel
            guard let chatID else { return }
            UserDefaults.standard.set(chatID, forKey: Self.lastChatIDKey)
        }
    }
    
    var title = "Agent Chat"
    var phase = "idle"
    var configured = true
    var message = ""
    var provider = AgentChatProvider.codex
    var codexModel = "gpt-5.6-sol"
    var codexModelOptions = ["gpt-5.6-sol", "gpt-5.6-terra", "gpt-5.6-luna"]
    var codexReasoningEffort = "medium"
    var codexReasoningEffortOptions = ["light", "medium", "high", "xhigh"]
    var fastMode = "standard"
    var fastModeOptions = ["standard", "fast"]
    var builtInModel = ""
    var builtInReasoningEffort = ""
    var builtInModelOptions: [AgentChatBuiltInModel] = []
    var webSearchEnabled = true
    var fullAccess = false
    var customInstructions = ""
    var approvalPolicies: [AgentChatApprovalPolicy] = []
    var messages: [AgentChatMessage] = []
    var activity: [AgentChatActivity] = []
    var queuedMessages: [String] = []
    var skills: [AgentChatSkill] = []
    var builtInSkills: [AgentChatBuiltInSkill] = []
    var openAIConnections: [AgentChatOpenAIConnection] = []
    var openAIActiveConnection: String?
    var openAIModelDefault = ""
    var openAIBaseURLDefault = ""
    var codexConnected = false
    var codexIssue: AgentChatCodexIssue?
    var codexContextWindow = 0
    var codexContextWindowDefault = 0
    var codexContextWindowMax = 0
    var sponsoredAvailable = false
    var sponsoredEligible = true
    var sponsoredMinMemoryMB = 0
    var sponsoredDailyUsage = 0.0
    var sponsoredWeeklyUsage = 0.0
    var sponsoredPlan: AgentChatSponsoredPlan?
    var upgradeURL: URL?
    var webSearchAvailable = true
    var imagesSupported = true
    var isStreamConnected = false
    var isCompacting = false
    var isUpdatingConnection = false
    var dismissedCommand: String?
    var pendingImages: [AgentChatImageInput] = []
    var chatHistory: [AgentChatSummary] = []
    var pendingApproval: AgentPendingApproval?
    var oauthStart: CodexOAuthStart?
    var errorMessage: String?
    var hasLoadedStatus = false
    var isLoading = false
    var isSending = false
    var isCreatingChat = false
    var settingsPresented = false
    var isAddingOpenAIConnection = false
    var editedOpenAIConnection: AgentChatOpenAIConnection?
    var chatHistoryLoading = false
    var isOpeningHistoryChat = false
    var isUpdatingPreferences = false
    var isResolvingApproval = false
    var isImportingImages = false
    var showsNewChatButton = false
    var deletingChatIDs: Set<String> = []
    var archivingChatIDs: Set<String> = []
    
    private var savedCustomInstructions = ""
    
    var shouldPoll: Bool {
        phase == "running" || phase == "waiting_approval"
    }
    
    var isRunning: Bool {
        phase == "running"
    }
    
    var transcript: [AgentChatTranscriptItem] {
        AgentChatTranscript.items(
            messages: messages,
            activity: activity,
            isRunning: isRunning,
            hidesPendingApproval: pendingApproval != nil
        )
    }
    
    var hasConversation: Bool {
        messages.contains { !$0.id.hasPrefix("local-") }
    }
    
    var commands: [AgentChatCommand] {
        var commands = [
            AgentChatCommand(token: "/compact", description: String(localized: "Summarize the conversation to free up context"), systemImage: "arrow.down.right.and.arrow.up.left", action: .compact),
            AgentChatCommand(token: "/new", description: String(localized: "Start a new chat"), systemImage: "square.and.pencil", action: .newChat),
            AgentChatCommand(token: "/archive", description: String(localized: "Archive this chat"), systemImage: "archivebox", action: .archive)
        ]
        
        let skillEntries = builtInSkills.map { (name: $0.name, description: $0.description) }
        + skills.map { (name: $0.name, description: $0.description.isEmpty ? String($0.instructions.prefix { $0 != "\n" }) : $0.description) }
        
        for skill in skillEntries {
            commands.append(AgentChatCommand(token: "$\(skill.name)", description: skill.description, systemImage: "bolt", action: nil))
            commands.append(AgentChatCommand(token: "/skill:\(skill.name)", description: skill.description, systemImage: "bolt", action: nil))
        }
        
        return commands
    }
    
    /// Commands matching a lone `/word` or `$word` that is still being typed
    var matchingCommands: [AgentChatCommand] {
        guard pendingApproval == nil,
              message != dismissedCommand,
              let first = message.first,
              first == "/" || first == "$",
              !message.contains(where: \.isWhitespace) else {
            return []
        }
        
        let typed = message.lowercased()
        return commands.filter { $0.token.lowercased().hasPrefix(typed) }
    }
    
    var canCompact: Bool {
        configured && hasConversation && !shouldPoll && pendingApproval == nil && !isCompacting
    }
    
    var activeOpenAIConnection: AgentChatOpenAIConnection? {
        openAIConnections.first { $0.id == openAIActiveConnection }
    }
    
    var activeChatHistory: [AgentChatSummary] {
        chatHistory.filter { !$0.archived }
    }
    
    var archivedChatHistory: [AgentChatSummary] {
        chatHistory.filter(\.archived)
    }
    
    var hasUnsavedCustomInstructions: Bool {
        customInstructions.trimmingCharacters(in: .whitespacesAndNewlines) != savedCustomInstructions
    }
    
    var isWaitingForMessage: Bool {
        isSending || isCompacting || (phase == "running" && pendingApproval == nil)
    }
    
    var preferencesLocked: Bool {
        isUpdatingPreferences || isUpdatingConnection || isSending || shouldPoll
    }

    var builtInReasoningEffortOptions: [String] {
        builtInModelOptions.first { $0.id == builtInModel }?.reasoningEfforts ?? []
    }

    var builtInModelTitle: String {
        builtInModelOptions.first { $0.id == builtInModel }?.title ?? builtInModel
    }

    var providerOptions: [AgentChatProvider] {
        var options: [AgentChatProvider] = []
        
        if sponsoredAvailable || provider == .builtIn {
            options.append(.builtIn)
        }
        
        options.append(.codex)
        
        if !openAIConnections.isEmpty || provider == .openAICompatible {
            options.append(.openAICompatible)
        }
        
        return options
    }

    init(serverId: String? = nil) {
        self.serverId = serverId
    }
    
    func load() async {
        // Logging out used to be kept on the device; the panel clears the Codex sign-in now
        UserDefaults.standard.removeObject(forKey: Self.legacyCodexLoggedOutKey)
        
        guard chatID == nil else {
            await refresh()
            return
        }
        
        // Like the panel: reopen the last chat, else the newest unarchived one, and only create a chat when there is none
        isLoading = true
        
        // The history list is only needed as a fallback, so it loads alongside the remembered chat instead of before it
        async let history: Void = fetchChatHistory()
        
        if let lastChatID = UserDefaults.standard.string(forKey: Self.lastChatIDKey),
           await activateChat(id: lastChatID, reportsErrors: false) {
            isLoading = false
            await history
            return
        }
        
        await history
        
        if let chat = activeChatHistory.first, await activateHistoryChat(chat) {
            isLoading = false
            return
        }
        
        await createChat()
    }
    
    func createChat(keepDisconnected: Bool = false, resetConversation: Bool = true) async {
        if resetConversation {
            showsNewChatButton = false
        }
        
        isCreatingChat = true
        defer {
            isCreatingChat = false
        }
        
        await performLoading {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChats.endpoint()
            apply(try await client.sendJSON(endpoint), keepDisconnected: keepDisconnected)
            
            if let chatID {
                let endpoint = try CalagopusGeneratedOperations.getApiClientExtensionsDevYolkiServeragentChatsChatUuid.endpoint(pathValues: ["chat_uuid": chatID])
                apply(try await client.sendJSON(endpoint), statusLoaded: true, keepDisconnected: keepDisconnected)
            }
        }
    }
    
    func refresh() async {
        guard let chatID else { return }
        
        await performLoading {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.getApiClientExtensionsDevYolkiServeragentChatsChatUuid.endpoint(pathValues: ["chat_uuid": chatID])
            let response = try await client.sendJSON(endpoint)
            guard self.chatID == chatID, !Task.isCancelled else { return }
            apply(response, statusLoaded: true)
        }
    }
    
    func syncAnimationState() {
        if shouldUseSiriAnimation {
            startTypingTaskIfNeeded()
        } else {
            typingTask?.cancel()
            typingTask = nil
            revealPendingMessages()
        }
    }

    func fetchChatHistory() async {
        guard !chatHistoryLoading else { return }
        
        chatHistoryLoading = true
        defer {
            chatHistoryLoading = false
        }
        errorMessage = nil
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.getApiClientExtensionsDevYolkiServeragentChats.endpoint()
            let json = try await client.sendJSON(endpoint)
            let chats = json.objectValue?["chats"]?.arrayValue?.compactMap(AgentChatSummary.init) ?? []
            
            chatHistory = chats.sorted {
                ($0.updatedAt ?? $0.createdAt ?? .distantPast) > ($1.updatedAt ?? $1.createdAt ?? .distantPast)
            }
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
    }
    
    func openHistoryChat(_ chat: AgentChatSummary) async {
        if await activateHistoryChat(chat) {
            settingsPresented = false
        }
    }
    
    func deleteHistoryChat(_ chat: AgentChatSummary) async {
        guard !deletingChatIDs.contains(chat.id) else { return }
        
        deletingChatIDs.insert(chat.id)
        defer {
            deletingChatIDs.remove(chat.id)
        }
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.deleteApiClientExtensionsDevYolkiServeragentChatsChatUuid.endpoint(pathValues: ["chat_uuid": chat.id])
            _ = try await client.send(endpoint, as: EmptyCalagopusResponse.self)
            
            let remainingChats = chatHistory.filter { $0.id != chat.id }
            chatHistory = remainingChats
            
            guard chat.id == chatID else { return }
            
            if let nextChat = remainingChats.first(where: { !$0.archived }) {
                _ = await activateHistoryChat(nextChat)
            } else {
                await createChat()
            }
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
    }
    
    func isDeletingChat(_ chat: AgentChatSummary) -> Bool {
        deletingChatIDs.contains(chat.id) || archivingChatIDs.contains(chat.id)
    }
    
    func setChatArchived(_ chat: AgentChatSummary, archived: Bool) async {
        guard !archivingChatIDs.contains(chat.id) else { return }
        
        archivingChatIDs.insert(chat.id)
        defer {
            archivingChatIDs.remove(chat.id)
        }
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.putApiClientExtensionsDevYolkiServeragentChatsChatUuidArchive.endpoint(
                pathValues: ["chat_uuid": chat.id],
                body: AgentChatArchiveRequest(archived: archived)
            )
            _ = try await client.send(endpoint, as: EmptyCalagopusResponse.self)
            
            await fetchChatHistory()
            
            guard archived, chat.id == chatID else { return }
            
            if let nextChat = activeChatHistory.first {
                _ = await activateHistoryChat(nextChat)
            } else {
                await createChat()
            }
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
    }
    
    private func activateHistoryChat(_ chat: AgentChatSummary) async -> Bool {
        await activateChat(id: chat.id)
    }
    
    /// - Parameter reportsErrors: Off for the remembered chat, which may have been deleted from the panel since
    private func activateChat(id: String, reportsErrors: Bool = true) async -> Bool {
        guard !isOpeningHistoryChat else { return false }

        isOpeningHistoryChat = true
        defer {
            isOpeningHistoryChat = false
        }
        errorMessage = nil

        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.getApiClientExtensionsDevYolkiServeragentChatsChatUuid.endpoint(pathValues: ["chat_uuid": id])
            let response = try await client.sendJSON(endpoint)
            try Task.checkCancellation()

            typingTask?.cancel()
            typingTask = nil
            hasLoadedStatus = false
            oauthStart = nil
            showsNewChatButton = true
            apply(response, statusLoaded: true)
            return true
        } catch is CancellationError {
            return false
        } catch {
            guard reportsErrors else {
                Logger().info("Remembered agent chat could not be reopened: \(error.localizedDescription)")
                return false
            }
            
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
            return false
        }
    }
    
    func sendMessage() async {
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // While the agent waits on questions, a typed message is the answer
        if let pendingApproval, !pendingApproval.questions.isEmpty, !trimmedMessage.isEmpty, pendingImages.isEmpty {
            message = ""
            await sendAnswer(.message(trimmedMessage))
            return
        }
        
        guard pendingApproval == nil else { return }
        guard !trimmedMessage.isEmpty || !pendingImages.isEmpty else { return }
        
        if pendingImages.isEmpty, let command = commands.first(where: { $0.token == trimmedMessage }), let action = command.action {
            message = ""
            await run(action)
            return
        }
        
        let submittedImages = pendingImages
        let isSteering = isRunning
        
        message = ""
        pendingImages = []
        showsNewChatButton = true
        
        if chatID == nil {
            await createChat(resetConversation: false)
        }
        
        guard let chatID else {
            message = trimmedMessage
            pendingImages = submittedImages
            showsNewChatButton = !messages.isEmpty
            return
        }
        
        if !isSteering, submittedImages.isEmpty {
            let order = (messages.map(\.order).max() ?? 0) + 1
            messages.append(AgentChatMessage(localUserMessage: trimmedMessage, order: order))
        }
        
        isSending = true
        errorMessage = nil
        
        do {
            let client = try CalagopusClientFactory.client()
            
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidMessage.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: AgentChatMessageRequest(message: trimmedMessage, images: submittedImages, server: serverId)
            )
            
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
        } catch {
            messages.removeAll { $0.id.hasPrefix("local-") }
            
            if message.isEmpty {
                message = trimmedMessage
            }
            if pendingImages.isEmpty {
                pendingImages = submittedImages
            }
            showsNewChatButton = !messages.isEmpty
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
        
        isSending = false
    }
    
    /// Runs a command picked from the menu; skills are filled in so input can follow them
    func select(_ command: AgentChatCommand) async {
        guard let action = command.action else {
            message = "\(command.token) "
            return
        }
        
        message = ""
        await run(action)
    }
    
    func run(_ action: AgentChatCommandAction) async {
        switch action {
        case .compact:
            await compact()
            
        case .newChat:
            await createChat()
            
        case .archive:
            await archiveCurrentChat()
        }
    }
    
    func compact() async {
        guard let chatID, canCompact else { return }
        
        isCompacting = true
        defer {
            isCompacting = false
        }
        
        do {
            let response = try await CalagopusClientFactory.client().compactAgentChat(id: chatID)
            guard self.chatID == chatID else { return }
            
            apply(response, statusLoaded: true)
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
    }
    
    func archiveCurrentChat() async {
        guard let chatID else { return }
        
        if chatHistory.isEmpty {
            await fetchChatHistory()
        }
        
        let summary = chatHistory.first { $0.id == chatID }
        
        guard let summary else {
            await createChat()
            return
        }
        
        await setChatArchived(summary, archived: true)
    }
    
    /// Keeps the chat in sync with the panel's live state stream, reconnecting with backoff
    func streamUpdates() async {
        var backoff = Duration.zero
        
        while !Task.isCancelled {
            guard let chatID else { return }
            
            do {
                let states = try CalagopusClientFactory.client().agentChatStates(chat: chatID)
                
                for try await json in states {
                    guard self.chatID == chatID else { return }
                    
                    isStreamConnected = true
                    backoff = .zero
                    apply(json, statusLoaded: true)
                }
            } catch is CancellationError {
                isStreamConnected = false
                return
            } catch {
                if Task.isCancelled {
                    isStreamConnected = false
                    return
                }
                
                Logger().error("Agent chat stream failed: \(error.localizedDescription)")
            }
            
            isStreamConnected = false
            backoff = backoff == .zero ? .milliseconds(500) : min(backoff * 2, .seconds(10))
            
            do {
                try await Task.sleep(for: backoff)
            } catch {
                return
            }
        }
    }
    
    func importImages(from urls: [URL]) async {
        guard canImportImages(urls.count) else { return }

        isImportingImages = true
        defer {
            isImportingImages = false
        }

        do {
            let images = try await Task.detached {
                try urls.map(AgentChatImageInput.from)
            }.value
            pendingImages.append(contentsOf: images)
        } catch {
            SystemAlert.error(error.localizedDescription)
        }
    }

    func importImages(from items: [PhotosPickerItem]) async {
        guard canImportImages(items.count) else { return }

        isImportingImages = true
        defer {
            isImportingImages = false
        }

        do {
            var images: [AgentChatImageInput] = []
            for item in items {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    throw AgentChatImageInputError.unreadable
                }

                let suggestedName = item.itemIdentifier?.suggestedFilename ?? "image-\(UUID().uuidString)"
                images.append(try AgentChatImageInput(name: suggestedName, data: data))
            }
            pendingImages.append(contentsOf: images)
        } catch {
            SystemAlert.error(error.localizedDescription)
        }
    }

    func removeImage(_ image: AgentChatImageInput) {
        pendingImages.removeAll {
            $0.id == image.id
        }
    }

    private func canImportImages(_ count: Int) -> Bool {
        guard !isImportingImages else { return false }
        guard pendingImages.count + count <= AgentChatImageInput.maxCount else {
            SystemAlert.error(AgentChatImageInputError.tooMany.localizedDescription)
            return false
        }

        return true
    }
    
    func stop() async {
        guard let chatID else { return }
        
        let queued = queuedMessages
        
        await performLoading {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidStop.endpoint(pathValues: ["chat_uuid": chatID])
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
            
            // Stopping drops queued messages, so the ones the agent never got go back to the composer
            let delivered = Set(messages.filter(\.isUser).map(\.targetContent))
            let restored = queued.filter { !$0.isEmpty && !delivered.contains($0) }
            
            if !restored.isEmpty {
                message = (restored + [message]).filter { !$0.isEmpty }.joined(separator: "\n\n")
            }
        }
    }
    
    func updatePreferences() async {
        preferencesUpdatePending = true
        guard !isUpdatingPreferences else { return }

        isUpdatingPreferences = true
        defer {
            isUpdatingPreferences = false
        }

        while preferencesUpdatePending {
            preferencesUpdatePending = false
            errorMessage = nil

            let requestedProvider = provider
            let requestedModel = codexModel
            let requestedReasoningEffort = codexReasoningEffort
            let requestedFastMode = fastMode
            let requestedBuiltInModel = builtInModel
            let requestedBuiltInReasoningEffort = builtInReasoningEffort
            let requestedWebSearchEnabled = webSearchEnabled
            let requestedFullAccess = fullAccess
            let requestedCustomInstructions = customInstructions.trimmingCharacters(in: .whitespacesAndNewlines)
            let requestedApprovalPolicies = approvalPolicies
            let requestedContextWindow = codexContextWindow
            let requestedSkills = skills

            if chatID == nil {
                await createChat(resetConversation: false)
                provider = requestedProvider
                codexModel = requestedModel
                codexReasoningEffort = requestedReasoningEffort
                fastMode = requestedFastMode
                if !requestedBuiltInModel.isEmpty {
                    builtInModel = requestedBuiltInModel
                    builtInReasoningEffort = requestedBuiltInReasoningEffort
                }
                webSearchEnabled = requestedWebSearchEnabled
                fullAccess = requestedFullAccess
                customInstructions = requestedCustomInstructions
                approvalPolicies = requestedApprovalPolicies
                codexContextWindow = requestedContextWindow
                skills = requestedSkills
            }

            guard let requestedChatID = chatID else { return }

            do {
                let client = try CalagopusClientFactory.client()
                let request = AgentChatPreferencesRequest(
                    provider: requestedProvider,
                    codexModel: requestedModel,
                    codexReasoningEffort: requestedReasoningEffort,
                    fastMode: requestedFastMode,
                    codexContextWindow: requestedContextWindow,
                    builtInModel: requestedBuiltInModel,
                    builtInReasoningEffort: requestedBuiltInReasoningEffort.isEmpty ? nil : requestedBuiltInReasoningEffort,
                    webSearchEnabled: requestedWebSearchEnabled,
                    fullAccess: requestedFullAccess,
                    customInstructions: requestedCustomInstructions,
                    skills: requestedSkills,
                    approvalPolicies: requestedApprovalPolicies
                )

                let endpoint = try CalagopusGeneratedOperations.putApiClientExtensionsDevYolkiServeragentChatsChatUuidPreferences.endpoint(
                    pathValues: ["chat_uuid": requestedChatID]
                )
                let preferencesEndpoint = CalagopusEndpoint(
                    operationID: endpoint.operationID,
                    method: endpoint.method,
                    path: endpoint.path,
                    queryItems: endpoint.queryItems,
                    body: .data(try request.jsonData(), contentType: "application/json")
                )

                let response = try await client.sendJSON(preferencesEndpoint)

                guard chatID == requestedChatID else {
                    preferencesUpdatePending = false
                    return
                }

                apply(
                    response,
                    statusLoaded: true,
                    preservesPreferences: true
                )

                if preferencesUpdatePending {
                    preferencesUpdatePending = provider != requestedProvider
                        || codexModel != requestedModel
                        || codexReasoningEffort != requestedReasoningEffort
                        || fastMode != requestedFastMode
                        || builtInModel != requestedBuiltInModel
                        || builtInReasoningEffort != requestedBuiltInReasoningEffort
                        || webSearchEnabled != requestedWebSearchEnabled
                        || fullAccess != requestedFullAccess
                        || customInstructions.trimmingCharacters(in: .whitespacesAndNewlines) != requestedCustomInstructions
                        || approvalPolicies != requestedApprovalPolicies
                        || codexContextWindow != requestedContextWindow
                        || skills != requestedSkills
                }
            } catch {
                preferencesUpdatePending = false
                errorMessage = error.localizedDescription
                SystemAlert.error(error)
            }
        }
    }
    
    func selectBuiltInModel(_ model: AgentChatBuiltInModel) async {
        guard builtInModel != model.id else { return }

        builtInModel = model.id
        if !model.reasoningEfforts.contains(builtInReasoningEffort) {
            builtInReasoningEffort = model.reasoningEfforts.first ?? ""
        }
        await updatePreferences()
    }

    func selectBuiltInReasoningEffort(_ effort: String) async {
        guard builtInReasoningEffortOptions.contains(effort),
              builtInReasoningEffort != effort else {
            return
        }

        builtInReasoningEffort = effort
        await updatePreferences()
    }

    func startCodexOAuth() async -> URL? {
        if chatID == nil {
            await createChat(keepDisconnected: true)
        }
        
        guard let chatID else { return nil }
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidCodexOauthStart.endpoint(pathValues: ["chat_uuid": chatID])
            
            if let oauthStart = CodexOAuthStart(try await client.sendJSON(endpoint)) {
                self.oauthStart = oauthStart
                
                if provider == .codex {
                    configured = false
                }
                
                return oauthStart.verificationURL
            }
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
        
        return nil
    }
    
    func finishCodexOAuth() async {
        guard let chatID else { return }
        
        await performLoading {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidCodexOauthFinish.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: CodexOAuthFinishRequest()
            )
            let json = try await client.sendJSON(endpoint)
            oauthStart = nil
            apply(json, statusLoaded: true)
        }
        
        // A first working provider is taken into use right away
        if codexConnected, !configured, provider != .codex {
            provider = .codex
            await updatePreferences()
        }
    }
    
    func logoutCodexIntegration() async {
        guard let chatID else {
            resetCodexIntegration()
            return
        }
        
        await performLoading {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.putApiClientExtensionsDevYolkiServeragentChatsChatUuidPreferences.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: AgentChatClearCodexRequest()
            )
            oauthStart = nil
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
        }
    }
    
    /// Saves, deletes or switches to an OpenAI-compatible connection
    func updateOpenAIConnection(_ change: AgentChatOpenAIConnectionChange, selectProvider: Bool = false) async -> Bool {
        if chatID == nil {
            await createChat(resetConversation: false)
        }
        
        guard let chatID else { return false }
        
        isUpdatingConnection = true
        defer {
            isUpdatingConnection = false
        }
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.putApiClientExtensionsDevYolkiServeragentChatsChatUuidPreferences.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: AgentChatConnectionRequest(
                    provider: selectProvider ? AgentChatProvider.openAICompatible.rawValue : nil,
                    openaiConnection: change
                )
            )
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
            return true
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
            return false
        }
    }
    
    func saveSkills(_ newSkills: [AgentChatSkill]) async {
        skills = newSkills
        await updatePreferences()
    }
    
    func resolveApproval(approved: Bool) async {
        guard let chatID else { return }
        
        isResolvingApproval = true
        
        let trimmedFeedback = message.trimmingCharacters(in: .whitespacesAndNewlines)
        let feedback = approved || trimmedFeedback.isEmpty ? nil : trimmedFeedback
        
        do {
            let client = try CalagopusClientFactory.client()
            
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidApproval.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: AgentChatApprovalRequest(approved: approved, message: feedback)
            )
            
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
            
            if feedback != nil {
                message = ""
            }
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
        
        isResolvingApproval = false
    }
    
    func answerQuestions(_ answers: [AgentQuestionAnswer]) async {
        await sendAnswer(.answers(answers))
    }
    
    func skipQuestions() async {
        await sendAnswer(.skip)
    }
    
    private func sendAnswer(_ request: AgentChatAnswerRequest) async {
        guard let chatID else { return }
        
        isResolvingApproval = true
        defer {
            isResolvingApproval = false
        }
        
        do {
            let client = try CalagopusClientFactory.client()
            let endpoint = try CalagopusGeneratedOperations.postApiClientExtensionsDevYolkiServeragentChatsChatUuidAnswer.endpoint(
                pathValues: ["chat_uuid": chatID],
                body: request
            )
            
            apply(try await client.sendJSON(endpoint), statusLoaded: true)
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
    }
    
    private func performLoading(_ action: () async throws -> Void) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await action()
        } catch {
            errorMessage = error.localizedDescription
            SystemAlert.error(error)
        }
        
        isLoading = false
    }
    
    private func apply(
        _ json: CalagopusJSON,
        statusLoaded: Bool = false,
        keepDisconnected: Bool = false,
        preservesPreferences: Bool = false
    ) {
        let chat = AgentChat(json)
        let shouldAnimateMessages = hasLoadedStatus && chatID == chat.id && shouldUseSiriAnimation
        let shouldPreservePreferences = preservesPreferences || isUpdatingPreferences
        
        chatID = chat.id
        title = chat.title
        showsNewChatButton = showsNewChatButton || !chat.messages.isEmpty
        phase = chat.phase
        configured = keepDisconnected ? false : chat.configured
        codexModelOptions = chat.codexModelOptions
        codexReasoningEffortOptions = chat.codexReasoningEffortOptions
        fastModeOptions = chat.fastModeOptions
        builtInModelOptions = chat.builtInModelOptions
        activity = chat.activity
        queuedMessages = chat.queuedMessages
        builtInSkills = chat.builtInSkills
        openAIConnections = chat.openAIConnections
        openAIActiveConnection = chat.openAIActiveConnection
        openAIModelDefault = chat.openAIModelDefault
        openAIBaseURLDefault = chat.openAIBaseURLDefault
        codexConnected = chat.codexConnected
        codexIssue = chat.codexIssue
        codexContextWindowDefault = chat.codexContextWindowDefault
        codexContextWindowMax = chat.codexContextWindowMax
        sponsoredAvailable = chat.sponsoredAvailable
        sponsoredEligible = chat.sponsoredEligible
        sponsoredMinMemoryMB = chat.sponsoredMinMemoryMB
        sponsoredDailyUsage = chat.sponsoredDailyUsage
        sponsoredWeeklyUsage = chat.sponsoredWeeklyUsage
        sponsoredPlan = chat.sponsoredPlan
        upgradeURL = chat.upgradeURL
        webSearchAvailable = chat.webSearchAvailable
        imagesSupported = chat.imagesSupported

        if !shouldPreservePreferences {
            provider = chat.provider
            codexModel = chat.codexModel
            codexReasoningEffort = chat.codexReasoningEffort
            fastMode = chat.fastMode
            builtInModel = chat.builtInModel
            builtInReasoningEffort = chat.builtInReasoningEffort
            webSearchEnabled = chat.webSearchEnabled
            fullAccess = chat.fullAccess
            customInstructions = chat.customInstructions
            approvalPolicies = chat.approvalPolicies
            codexContextWindow = chat.codexContextWindow
            
            if skills != chat.skills {
                skills = chat.skills
            }
        }
        
        savedCustomInstructions = chat.customInstructions

        messages = mergedMessages(
            from: chat.messages,
            animateAssistantMessages: shouldAnimateMessages
        )
        pendingApproval = chat.pendingApproval
        hasLoadedStatus = hasLoadedStatus || statusLoaded
        startTypingTaskIfNeeded()
    }
    
    private func resetCodexIntegration() {
        typingTask?.cancel()
        typingTask = nil
        chatID = nil
        showsNewChatButton = false
        title = "Agent Chat"
        phase = "idle"
        configured = false
        provider = .codex
        message = ""
        fastMode = "standard"
        fastModeOptions = ["standard", "fast"]
        builtInModel = ""
        builtInReasoningEffort = ""
        builtInModelOptions = []
        webSearchEnabled = true
        fullAccess = false
        customInstructions = ""
        savedCustomInstructions = ""
        approvalPolicies = []
        messages = []
        activity = []
        queuedMessages = []
        pendingApproval = nil
        oauthStart = nil
        codexConnected = false
        hasLoadedStatus = true
    }
    
    private func mergedMessages(
        from incomingMessages: [AgentChatMessage],
        animateAssistantMessages: Bool
    ) -> [AgentChatMessage] {
        let existingMessagesByID = messages.reduce(into: [String: AgentChatMessage]()) {
            $0[$1.id] = $1
        }
        
        return incomingMessages.map {
            var message = $0
            
            guard animateAssistantMessages, !message.isUser else {
                message.content = message.targetContent
                return message
            }
            
            message.content = existingMessagesByID[message.id]?.content ?? ""
            
            return message
        }
    }
    
    private func startTypingTaskIfNeeded() {
        guard messages.contains(where: { !$0.isUser && !$0.isFullyRevealed }) else {
            return
        }
        
        guard shouldUseSiriAnimation else {
            revealPendingMessages()
            return
        }
        
        guard typingTask == nil else {
            return
        }
        
        typingTask = Task { [weak self] in
            await self?.runTypingLoop()
        }
    }
    
    private func runTypingLoop() async {
        while !Task.isCancelled {
            guard let messageIndex = messages.firstIndex(where: { !$0.isUser && !$0.isFullyRevealed }) else {
                break
            }
            
            guard shouldUseSiriAnimation else {
                revealPendingMessages()
                break
            }
            
            let message = messages[messageIndex]
            let displayedCount = message.content.count
            let targetText = message.targetContent
            let targetCount = targetText.count
            
            if !targetText.hasPrefix(message.content) {
                let commonPrefixCount = commonPrefixCount(
                    between: message.content,
                    and: targetText
                )
                
                messages[messageIndex].content = String(targetText.prefix(commonPrefixCount))
                continue
            }
            
            let remainingCount = targetCount - displayedCount
            
            let step = switch remainingCount {
            case 25...: 4
            case 10...24: 2
            default: 1
            }
            
            messages[messageIndex].content = String(targetText.prefix(min(displayedCount + step, targetCount)))
            
            do {
                try await Task.sleep(for: .milliseconds(18))
            } catch {
                break
            }
        }
        
        typingTask = nil
    }
    
    private func revealPendingMessages() {
        for index in messages.indices where !messages[index].isUser {
            messages[index].content = messages[index].targetContent
        }
    }
    
    private var shouldUseSiriAnimation: Bool {
        store.bigAssAnimations
    }
    
    private func commonPrefixCount(between lhs: String, and rhs: String) -> Int {
        zip(lhs, rhs)
            .prefix { $0 == $1 }
            .count
    }
}
