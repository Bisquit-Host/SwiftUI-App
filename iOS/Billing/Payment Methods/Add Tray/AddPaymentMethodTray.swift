import ScrechKit

/// Multi-step sheet that resizes to the current step
struct AddPaymentMethodTray: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: ValueStore
    
    @State private var vm = AddPaymentMethodVM()
    
    let options: [PaymentMethodOption]
    
    var body: some View {
        @Bindable var vm = vm
        
        ZStack {
            if vm.isAdded {
                NavigationStack {
                    AddPaymentMethodPageView("Payment method added", id: AddPaymentMethodPageID.added) {
                        PaymentMethodAddedView()
                    }
                    .toolbar {
                        closeButton
                    }
                }
                .transition(isAnimated ? AnyTransition(.blurReplace(.upUp)) : .opacity)
            } else {
                NavigationStack(path: $vm.path) {
                    AddPaymentMethodPageView("Add payment method", id: AddPaymentMethodPageID.options) {
                        AddPaymentMethodOptionsView(options: options)
                    }
                    .toolbar {
                        closeButton
                    }
                    .navigationDestination(for: PaymentMethodOption.self) { option in
                        AddPaymentMethodPageView(option.title, id: option.rawValue) {
                            AddPaymentMethodOptionView(option)
                        }
                        .navigationBarBackButtonHidden(vm.isSaving)
                        .toolbar {
                            closeButton
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(isAnimated ? .bouncy : .default, value: vm.isAdded)
        .presentationDetents([.height(vm.pageHeights[vm.visiblePageID] ?? 360)])
        .interactiveDismissDisabled(vm.isSaving)
        .environment(vm)
    }
    
    /// Uses the sheet's dismiss, since a pushed page's own dismiss would only pop it
    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Close", systemImage: "xmark", role: .close) {
                dismiss()
            }
            .disabled(vm.isSaving)
        }
    }
    
    private var isAnimated: Bool {
        store.bigAssAnimations && !reduceMotion
    }
}

#Preview {
    Text("Preview")
        .sheet(isPresented: .constant(true)) {
            AddPaymentMethodTray(options: [.tbankCard, .sbp, .stripeCard])
                .environmentObject(ValueStore())
        }
        .darkSchemePreferred()
}
