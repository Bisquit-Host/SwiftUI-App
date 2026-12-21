import ScrechKit

struct EmailVerificationResendButton: View {
    @Environment(EmailVerificationVM.self) private var vm
    
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = remainingSeconds(at: context.date)
            
            VStack {
                AsyncButton(action: vm.resend) {
                    Text(vm.isSending ? "Sending..." : "Resend")
                        .frame(maxWidth: .infinity)
                }
#if os(visionOS)
                .buttonStyle(.borderedProminent)
#else
                .buttonStyle(.glassProminent)
#endif
                .tint(.orange)
                .disabled(vm.isSending || remaining > 0)
                
                if remaining > 0 {
                    Text("Resend available in \(remaining) sec")
                        .caption()
                        .secondary()
                        .monospacedDigit()
                }
            }
        }
    }
    
    private func remainingSeconds(at date: Date) -> Int {
        guard let availableDate = vm.resendAvailableDate else { return 0 }
        
        return max(0, Int(availableDate.timeIntervalSince(date).rounded(.up)))
    }
}
