enum AgentChatTranscript {
    /// Interleaves messages with the tool activity between them, grouping consecutive activity
    static func items(
        messages: [AgentChatMessage],
        activity: [AgentChatActivity],
        isRunning: Bool,
        hidesPendingApproval: Bool
    ) -> [AgentChatTranscriptItem] {
        let visibleMessages = messages.filter {
            $0.isUser || !$0.targetContent.hasPrefix("Approval required:")
        }
        
        let visibleActivity = activity.filter {
            !$0.isInstructionMarker && !(hidesPendingApproval && $0.status == .pendingApproval)
        }
        
        let hasCompleteOrdering = visibleMessages.allSatisfy { $0.order > 0 } && visibleActivity.allSatisfy { $0.order > 0 }
        
        enum Entry {
            case message(AgentChatMessage)
            case activity(AgentChatActivity)
        }
        
        var entries: [Entry]
        
        if hasCompleteOrdering {
            let messageEntries = visibleMessages.map { (order: $0.order, entry: Entry.message($0)) }
            let activityEntries = visibleActivity.map { (order: $0.order, entry: Entry.activity($0)) }
            
            entries = (messageEntries + activityEntries)
                .enumerated()
                .sorted { ($0.element.order, $0.offset) < ($1.element.order, $1.offset) }
                .map(\.element.entry)
        } else {
            // Older chats have no shared ordering, so their activity is shown after the conversation
            entries = visibleMessages.map(Entry.message) + visibleActivity.map(Entry.activity)
        }
        
        var items: [AgentChatTranscriptItem] = []
        var pendingActivity: [AgentChatActivity] = []
        
        func flushActivity(isLive: Bool = false) {
            guard !pendingActivity.isEmpty else { return }
            
            items.append(.activity(pendingActivity, isLive: isLive))
            pendingActivity = []
        }
        
        for entry in entries {
            switch entry {
            case .activity(let activity):
                pendingActivity.append(activity)
                
            case .message(let message):
                flushActivity()
                items.append(.message(message))
            }
        }
        
        flushActivity(isLive: isRunning)
        
        return items
    }
}
