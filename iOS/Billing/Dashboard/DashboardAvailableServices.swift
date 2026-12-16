import SwiftUI

struct DashboardAvailableServices: View {
    @Environment(DashboardVM.self) private var dashboardVM
    @State private var subscriptionsVM = SubscriptionsVM()
    
    var body: some View {
        BillingSectionCard(showsBackground: false) {
            Text("Available services")
                .headline()
            
            DashboardCard(.cloud, tint: .orange)
            DashboardCard(.game, tint: .indigo)
            DashboardCard(.bot, tint: .green)
            
            // Users without operations only see in-app purchases
            if subscriptionsVM.isAvailable {
                DashboardSubscriptionsCard()
                    .environment(subscriptionsVM)
            }
        }
        .task(id: dashboardVM.user?.id) {
            await subscriptionsVM.fetchAvailability()
        }
    }
}
