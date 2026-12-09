import ScrechKit

struct AddPaymentMethodOptionsView: View {
    @Environment(AddPaymentMethodVM.self) private var vm
    
    let options: [PaymentMethodOption]
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                ForEach(options) {
                    AddPaymentMethodOptionRowView($0)
                }
            }
            
            Text("By continuing, you agree to save the payment method and to automatic charges for service renewals. Turn it off in the service settings or by deleting the method")
                .footnote()
                .secondary()
                .multilineTextAlignment(.center)
            
            AddPaymentMethodPrimaryButton("Continue") {
                guard let option = vm.selectedOption else { return }
                vm.open(option)
            }
            .disabled(vm.selectedOption == nil)
        }
        .onAppear {
            if vm.selectedOption == nil {
                vm.selectedOption = options.first
            }
        }
        .sensoryFeedback(.selection, trigger: vm.selectedOption)
    }
}
