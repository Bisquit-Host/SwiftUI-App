import ScrechKit

struct PaymentMethodsEmptyView: View {
    @Environment(PaymentMethodsVM.self) private var vm
    @Environment(DashboardVM.self) private var dashboardVM
    
    var body: some View {
        if vm.isLoading {
            ProgressView()
                .containerRelativeFrame(.vertical, alignment: .center)
        } else if vm.loadFailed {
            ContentUnavailableView {
                Label("Payment methods couldn't be loaded", systemImage: "wifi.exclamationmark")
            } actions: {
                AsyncButton("Try again") {
                    await vm.fetchIfAvailable(currency: dashboardVM.user?.currency)
                }
                .buttonStyle(.bordered)
            }
        } else {
            ContentUnavailableView(
                "No saved payment methods",
                systemImage: "creditcard",
                description: Text("Auto-renewal only uses your balance. Add a payment method to cover the rest")
            )
        }
    }
}
