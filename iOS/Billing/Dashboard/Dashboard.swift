import ScrechKit

struct Dashboard: View {
    @State private var ticketVM = TicketListVM()
    @State private var myServicesVM = DashboardMyServicesVM()
    @Environment(DashboardVM.self) private var vm
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var store: ValueStore
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if vm.user?.emailVerified == false {
                    EmailVerificationCard()
                        .padding(.horizontal)
                }
                
                DashboardMyServicesSection()
                    .environment(myServicesVM)
                
                DashboardAvailableServices()
                
                DashboardActiveTicketsSection()
                    .environment(ticketVM)
                
                DashboardSupportSection()
            }
        }
        .navigationBarBackButtonHidden()
        .scrollIndicators(.never)
        .refreshableTask {
            refresh()
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                refresh()
            }
        }
        .animation(.default, value: vm.user)
        .animation(store.bigAssAnimations && !reduceMotion ? .smooth : nil, value: myServicesVM.state)
    }
    
    private func refresh() {
        Task {
            await vm.fetchUserInfo {
                _ = deleteBillingSessionToken()
                store.accessToken = nil
                store.updateAccessToken()
            }
        }
    }
}

#Preview {
    NavigationStack {
        Dashboard()
    }
    .environment(DashboardVM())
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
