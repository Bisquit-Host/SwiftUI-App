import ScrechKit

struct AutoRenewToggle: View {
    @Environment(DashboardVM.self) private var dashboardVM
    @State private var paymentMethodsVM = PaymentMethodsVM()
    
    @Binding var autorenewToggle: Bool
    @Binding var syncedAutorenew: Bool
    let autorenew: Bool
    let isPerformingAction: Bool
    let action: (Bool) async -> Bool
    
    @State private var alertRenewInfo = false
    
    var body: some View {
        Toggle(isOn: $autorenewToggle) {
            HStack(spacing: 5) {
                Text("Auto-renew")
                
                SFButton("questionmark.circle.fill") {
                    alertRenewInfo = true
                }
                .footnote()
                .secondary()
            }
        }
        .toggleStyle(.switch)
        .disabled(isPerformingAction)
        .subheadline()
        .task(id: autorenew) {
            syncedAutorenew = autorenew
            autorenewToggle = autorenew
        }
        .onChange(of: autorenewToggle) { _, newValue in
            guard newValue != syncedAutorenew else { return }
            
            Task {
                let actualValue = await action(newValue)
                syncedAutorenew = actualValue
                autorenewToggle = actualValue
            }
        }
        .alert("Auto-renew", isPresented: $alertRenewInfo) {
            
        } message: {
            if paymentMethodsVM.isAvailable {
                Text("Automatically charges the one-month amount from your billing balance first, then from your default payment method")
            } else {
                Text("Automatically charges the one-month amount from your billing balance, not from your bank account")
            }
        }
        .task {
            await paymentMethodsVM.fetchIfAvailable(currency: dashboardVM.user?.currency)
        }
        
        if syncedAutorenew, paymentMethodsVM.isAvailable {
            AutoRenewPaymentMethodButton()
                .environment(paymentMethodsVM)
        }
    }
}

//#Preview {
//    AutoRenewToggle()
//}
