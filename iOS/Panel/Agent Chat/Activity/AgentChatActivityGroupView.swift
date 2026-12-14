import ScrechKit

struct AgentChatActivityGroupView: View {
    @EnvironmentObject private var store: ValueStore
    
    let activities: [AgentChatActivity]
    let isLive: Bool
    
    @State private var isExpanded = false
    
    /// Approval waits never hide, so the request stays visible
    private var isCollapsible: Bool {
        !activities.contains { $0.status == .pendingApproval }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !isCollapsible {
                ForEach(activities) {
                    AgentChatActivityRow(activity: $0)
                }
            } else if isLive && !isExpanded, let latest = activities.last {
                Button {
                    toggle()
                } label: {
                    HStack(alignment: .firstTextBaseline) {
                        AgentChatActivityRow(activity: latest)
                        
                        ProgressView()
                            .controlSize(.mini)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .id(latest.id)
                .transition(.opacity)
            } else {
                Button {
                    toggle()
                } label: {
                    AgentChatActivitySummaryRow(activities: activities, isExpanded: isExpanded)
                }
                .buttonStyle(.plain)
                
                if isExpanded {
                    ForEach(activities) {
                        AgentChatActivityRow(activity: $0)
                    }
                    .padding(.leading, 4)
                    .transition(.opacity)
                }
            }
        }
        .animation(store.bigAssAnimations ? .default : nil, value: activities.last?.id)
    }
    
    private func toggle() {
        if store.bigAssAnimations {
            withAnimation(.snappy) {
                isExpanded.toggle()
            }
        } else {
            isExpanded.toggle()
        }
    }
}
