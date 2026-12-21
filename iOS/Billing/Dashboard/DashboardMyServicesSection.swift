import SwiftUI

struct DashboardMyServicesSection: View {
    @Environment(DashboardMyServicesVM.self) private var vm
    
    var body: some View {
        BillingSectionCard("My services", showsBackground: false) {
            switch vm.state {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                
            case .testAccess:
                DashboardTestAccessRequestView()
                
            case .empty:
                Text("No services yet")
                    .secondary()
                    .footnote()
                
            case .loaded:
                ForEach(vm.services, id: \.listID) {
                    MyServiceCard($0)
                }
            }
        }
        .task {
            await vm.reload()
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: .billingMyServicesShouldRefresh) {
                await vm.reload()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMyServicesSection()
            .environment(DashboardVM())
            .environment(DashboardMyServicesVM())
    }
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
