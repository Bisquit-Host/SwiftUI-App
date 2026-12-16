import SwiftUI

struct DashboardSubscriptionsCard: View {
    @Environment(DashboardVM.self) private var dashboardVM
    @Environment(SubscriptionsVM.self) private var vm
    
    var body: some View {
        NavigationLink {
            // Pushed views don't inherit the environment set inside the stack
            SubscriptionsView()
                .environment(vm)
                .environment(dashboardVM)
        } label: {
            DashboardCardLabel("Subscriptions", description: "Monthly plans", icon: "repeat", tint: .pink)
                .padding(10)
                .dashboardButtonCardBackground()
        }
        .buttonStyle(.plain)
    }
}
