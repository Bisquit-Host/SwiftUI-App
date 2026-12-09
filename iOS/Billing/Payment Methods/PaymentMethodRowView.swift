import ScrechKit
import BisquitoNet

struct PaymentMethodRowView: View {
    @Environment(PaymentMethodsVM.self) private var vm
    @Environment(DashboardVM.self) private var dashboardVM
    
    private let method: PaymentMethod
    private let showsActions: Bool
    
    init(_ method: PaymentMethod, showsActions: Bool = true) {
        self.method = method
        self.showsActions = showsActions
    }
    
    @State private var dialogDelete = false
    
    var body: some View {
        HStack(spacing: 12) {
            PaymentMethodIconView(method)
            
            ZStack(alignment: .leading) {
                // Reserves three lines so every method has the same height
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: " ")
                        .subheadline(.semibold)
                    
                    Text(verbatim: " ")
                        .footnote()
                    
                    Text(verbatim: " ")
                        .footnote()
                }
                .hidden()
                .accessibilityHidden(true)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(method.title)
                        .subheadline(.semibold)
                    
                    if let detail = method.detail {
                        Text(detail)
                            .footnote()
                            .monospacedDigit()
                            .secondary()
                    }
                    
                    if let expiration = method.expiration {
                        Text(expiration)
                            .footnote()
                            .monospacedDigit()
                            .foregroundStyle(method.isExpired ? .red : .secondary)
                    }
                }
            }
            .lineLimit(1)
            
            Spacer()
            
            HStack(spacing: 0) {
                if method.isDefault {
                    Text("Default")
                        .caption(.semibold)
                        .foregroundStyle(.green)
                }
                
                if showsActions {
                    actions
                }
            }
        }
        .confirmationDialog("Delete payment method?", isPresented: $dialogDelete, titleVisibility: .visible) {
            AsyncButton("Delete", role: .destructive) {
                if await vm.delete(method, currency: dashboardVM.user?.currency) {
                    SystemAlert.done("Payment method deleted")
                }
            }
        } message: {
            Text("Auto-renewal will no longer charge it")
        }
    }
    
    private var actions: some View {
        Menu {
            if !method.isDefault {
                AsyncButton("Set as default", systemImage: "checkmark.circle") {
                    if await vm.setDefault(method, currency: dashboardVM.user?.currency) {
                        SystemAlert.done("Default payment method updated")
                    }
                }
            }
            
            Button("Delete", systemImage: "trash", role: .destructive) {
                dialogDelete = true
            }
        } label: {
            Image(systemName: "ellipsis")
                .frame(width: 32, height: 32)
                .contentShape(.rect)
        }
        .accessibilityLabel("Actions")
        .disabled(vm.pendingMethodID != nil)
    }
}

#Preview {
    PaymentMethodRowView(.init(id: 1, gatewayId: "stripe", brand: "visa", last4: "4242", expMonth: 9, expYear: 2030, isDefault: true), showsActions: false)
        .padding()
        .darkSchemePreferred()
}
