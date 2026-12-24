import ScrechKit
import WebKit

struct StripeCardView: View {
    @Environment(AddPaymentMethodVM.self) private var tray
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric private var fontSize = 17.0
    @ScaledMetric private var fieldHeight = 50.0
    
    @State private var vm = StripeCardVM()
    @State private var loadAttempt = 0
    
    var body: some View {
        VStack(spacing: 20) {
            if vm.phase == .failed {
                Text("The card form couldn't be loaded")
                    .subheadline()
                    .foregroundStyle(.red)
                
                AddPaymentMethodPrimaryButton("Try again") {
                    loadAttempt += 1
                }
            } else {
                if vm.phase != .authenticating {
                    StripeCardPreviewView(vm.fields)
                }
                
                WebView(vm.page)
                    .webViewContentBackground(.hidden)
                    .webViewBackForwardNavigationGestures(.disabled)
                    .webViewLinkPreviews(.disabled)
                    .scrollDisabled(vm.phase != .authenticating)
                    .frame(height: vm.phase == .authenticating ? 480 : fieldHeight * 2 + 12)
                    .opacity(vm.phase == .loading ? 0 : 1)
                    .overlay {
                        if vm.phase == .loading {
                            ProgressView()
                        }
                    }
                
                if let errorMessage = vm.errorMessage ?? vm.fields.error {
                    Text(errorMessage)
                        .footnote()
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
                
                if vm.phase != .authenticating {
                    AddPaymentMethodPrimaryButton("Save card", isLoading: vm.isSaving) {
                        guard let method = await vm.save() else { return }
                        tray.finish(with: method)
                    }
                    .disabled(!vm.canSave)
                }
                
                Label("Stripe processes your card, \(Brand.name) never sees its number", systemImage: "lock.fill")
                    .footnote()
                    .secondary()
            }
        }
        .task(id: loadAttempt) {
            await vm.load(isDark: colorScheme == .dark, fontSize: fontSize, fieldHeight: fieldHeight)
        }
        .onChange(of: [colorScheme == .dark ? 1 : 0, fontSize, fieldHeight]) {
            Task {
                await vm.restyle(isDark: colorScheme == .dark, fontSize: fontSize, fieldHeight: fieldHeight)
            }
        }
        .onChange(of: vm.isSaving && vm.phase != .authenticating) { _, isSaving in
            // The bank confirmation can be abandoned
            tray.isSaving = isSaving
        }
    }
}
