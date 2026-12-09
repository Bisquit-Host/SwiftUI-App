import ScrechKit

/// Shows what auto-renewal charges after the balance
struct AutoRenewPaymentMethodButton: View {
    @Environment(PaymentMethodsVM.self) private var vm
    
    @State private var sheetPaymentMethods = false
    
    var body: some View {
        Button {
            sheetPaymentMethods = true
        } label: {
            LabeledContent {
                HStack(spacing: 5) {
                    if let method = vm.defaultMethod {
                        Text([method.title, method.detail].compactMap(\.self).joined(separator: " "))
                            .foregroundStyle(method.isExpired ? .red : .secondary)
                    } else {
                        Text("Add")
                            .foregroundStyle(.tint)
                    }
                    
                    Image(systemName: "chevron.right")
                        .footnote(.semibold)
                        .tertiary()
                        .accessibilityHidden(true)
                }
                .lineLimit(1)
            } label: {
                Text("Payment method")
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .subheadline()
        .sheet($sheetPaymentMethods) {
            NavigationStack {
                PaymentMethodsView()
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            DismissButton()
                        }
                    }
            }
        }
    }
}
