import ScrechKit

struct AgentChatActivitySummaryRow: View {
    let activities: [AgentChatActivity]
    let isExpanded: Bool
    
    private var hasFailure: Bool {
        activities.contains { $0.status == .error }
    }
    
    private var systemImage: String {
        if hasFailure {
            return "xmark"
        }
        
        let categories = Set(activities.map(\.category))
        return categories.count == 1 ? categories.first?.systemImage ?? "wrench.and.screwdriver" : "wrench.and.screwdriver"
    }
    
    private var summary: String {
        var counts: [(category: AgentChatActivityCategory, count: Int)] = []
        
        for activity in activities {
            if let index = counts.firstIndex(where: { $0.category == activity.category }) {
                counts[index].count += 1
            } else {
                counts.append((activity.category, 1))
            }
        }
        
        return counts
            .map { $0.category.summary($0.count) }
            .joined(separator: " · ")
    }
    
    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .frame(width: 18)
            
            Text(summary)
                .lineLimit(1)
            
            Image(systemName: "chevron.right")
                .caption2()
                .rotationEffect(.degrees(isExpanded ? 90 : 0))
        }
        .subheadline()
        .foregroundStyle(hasFailure ? .red : .secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}
