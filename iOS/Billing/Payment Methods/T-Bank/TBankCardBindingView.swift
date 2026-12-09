import ScrechKit

struct TBankCardBindingView: View {
    @Environment(AddPaymentMethodVM.self) private var tray
    
    @State private var vm = TBankCardBindingVM()
    @State private var safariCover = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(.tbank)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 16))
                .accessibilityHidden(true)
            
            Text("Enter your card on the T-Bank page, then close it to come back here")
                .subheadline()
                .secondary()
                .multilineTextAlignment(.center)
            
            if let errorMessage = vm.errorMessage {
                Text(errorMessage)
                    .footnote()
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            
            AddPaymentMethodPrimaryButton(vm.paymentURL == nil ? "Open the bank page" : "Check again", isLoading: vm.isLoading) {
                if vm.paymentURL == nil {
                    await openBankPage()
                } else {
                    await confirm()
                }
            }
            
            if vm.paymentURL != nil {
                AsyncButton("Start over") {
                    await openBankPage()
                }
                .subheadline(.semibold)
                .disabled(vm.isLoading)
            }
        }
        .safariCover($safariCover, url: vm.paymentURL ?? "")
        .onChange(of: safariCover) { _, isPresented in
            guard !isPresented else { return }
            
            Task {
                await confirm()
            }
        }
    }
    
    private func openBankPage() async {
        guard await vm.start() else { return }
        safariCover = true
    }
    
    private func confirm() async {
        guard let method = await vm.confirm() else { return }
        tray.finish(with: method)
    }
}
