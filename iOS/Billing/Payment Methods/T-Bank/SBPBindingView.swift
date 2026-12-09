import ScrechKit
import BisquitoNet

struct SBPBindingView: View {
    @Environment(AddPaymentMethodVM.self) private var tray
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var store: ValueStore
    
    @State private var vm = SBPBindingVM()
    
    var body: some View {
        VStack(spacing: 20) {
            if let binding = vm.binding {
                SBPQRCodeView(binding.data)
                    .transition(isAnimated ? AnyTransition(.blurReplace.combined(with: .scale(0.8))) : .opacity)
                
                Text("Scan the QR code in your bank app or tap the button below")
                    .subheadline()
                    .secondary()
                    .multilineTextAlignment(.center)
                
                HStack {
                    ProgressView()
                    
                    Text("Waiting for your bank")
                }
                .footnote()
                .secondary()
                
                AddPaymentMethodPrimaryButton("Open in bank app") {
                    guard let url = URL(string: binding.data) else { return }
                    openURL(url)
                }
            } else if let errorMessage = vm.errorMessage {
                Text(errorMessage)
                    .subheadline()
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                
                AddPaymentMethodPrimaryButton("Try again", action: vm.start)
            } else {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, minHeight: 240)
                    .transition(.opacity)
            }
        }
        .animation(isAnimated ? .bouncy : .default, value: vm.binding?.requestKey)
        .animation(isAnimated ? .bouncy : .default, value: vm.errorMessage == nil)
        .task {
            await vm.start()
        }
        .task(id: vm.binding?.requestKey) {
            guard let state = await vm.waitForBank() else { return }
            tray.finish(with: state.method)
        }
    }
    
    private var isAnimated: Bool {
        store.bigAssAnimations && !reduceMotion
    }
}
