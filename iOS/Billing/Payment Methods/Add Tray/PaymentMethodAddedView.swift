import ScrechKit

struct PaymentMethodAddedView: View {
    @Environment(AddPaymentMethodVM.self) private var vm
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: ValueStore
    
    @State private var isShown = false
    
    var body: some View {
        VStack(spacing: 20) {
            if let method = vm.addedMethod {
                BillingSectionCard {
                    PaymentMethodRowView(method, showsActions: false)
                }
                .frame(maxWidth: 360)
                .offset(y: isShown ? 0 : 24)
                .opacity(isShown ? 1 : 0)
            }
            
            Image(systemName: "checkmark.circle.fill")
                .largeTitle()
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: isAnimated && isShown)
                .accessibilityHidden(true)
            
            Text("Auto-renewal can now charge it when your balance is not enough")
                .subheadline()
                .secondary()
                .multilineTextAlignment(.center)
            
            AddPaymentMethodPrimaryButton("Done") {
                dismiss()
            }
        }
        .sensoryFeedback(.success, trigger: isShown)
        .onAppear {
            withAnimation(isAnimated ? .bouncy(duration: 0.6) : nil) {
                isShown = true
            }
        }
    }
    
    private var isAnimated: Bool {
        store.bigAssAnimations && !reduceMotion
    }
}
