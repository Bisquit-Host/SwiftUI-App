import ScrechKit

struct PaymentMethodsLink: View {
    @Environment(DashboardVM.self) private var dashboardVM
    @State private var vm = PaymentMethodsVM()
    
    var body: some View {
        NavigationLink {
            // Pushed views don't inherit the environment set inside the stack
            PaymentMethodsView()
                .environment(vm)
                .environment(dashboardVM)
        } label: {
            Label("Payment methods", systemImage: "creditcard.fill")
        }
    }
}
