import ScrechKit

struct AgentChatSponsoredSettings: View {
    @Environment(AgentChatVM.self) private var vm
    
    @State private var subscriptionsVM = SubscriptionsVM()
    @State private var dashboardVM = DashboardVM()
    
    private var title: String {
        if let plan = vm.sponsoredPlan {
            return String(localized: "\(plan.name) plan")
        }
        
        return vm.sponsoredEligible ? String(localized: "Included with your server") : String(localized: "Requires a server")
    }
    
    var body: some View {
        Section {
            LabeledContent(title, value: vm.builtInModelTitle)
            
            if vm.sponsoredEligible {
                AgentChatUsageRow(title: "Daily limit", fraction: vm.sponsoredDailyUsage)
                
                AgentChatUsageRow(title: "Weekly limit", fraction: vm.sponsoredWeeklyUsage)
            }
            
            if vm.sponsoredPlan == nil, vm.upgradeURL != nil {
                NavigationLink {
                    SubscriptionsView()
                        .environment(subscriptionsVM)
                        .environment(dashboardVM)
                } label: {
                    Label("Upgrade", systemImage: "arrow.up.circle")
                }
            }
        } header: {
            Text("Included model")
        } footer: {
            if !vm.sponsoredEligible {
                Text("Available to users who own at least one server. Connect Codex or your own API key instead")
            }
        }
    }
}

#Preview {
    List {
        AgentChatSponsoredSettings()
    }
    .darkSchemePreferred()
    .environment(AgentChatVM())
}
