import SwiftUI

struct SubscriptionsView: View {
    @Environment(SubscriptionsVM.self) private var vm
    @Environment(DashboardVM.self) private var dashboardVM
    
    var body: some View {
        @Bindable var vm = vm
        
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let products = vm.products {
                    if products.isEmpty {
                        ContentUnavailableView(
                            "No subscriptions yet",
                            systemImage: "repeat",
                            description: Text("Plans you can subscribe to will show up here")
                        )
                    } else {
                        ForEach(products) {
                            SubscriptionProductSection($0)
                        }
                    }
                } else if let loadError = vm.loadError {
                    SubscriptionsErrorView(loadError)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                }
            }
            .padding()
        }
        .navigationTitle("Subscriptions")
        .scrollIndicators(.never)
        .background(.background.opacity(0.9))
        .animation(.default, value: vm.products)
        .refreshableTask {
            await vm.fetch()
            await dashboardVM.fetchUserInfo()
        }
        .sheet($vm.sheetTopup) {
            NavigationStack {
                if let user = dashboardVM.user {
                    SheetTopup(user)
                        .environment(dashboardVM)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SubscriptionsView()
    }
    .environment(SubscriptionsVM())
    .environment(DashboardVM())
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
