import ScrechKit

struct EmailVerificationCard: View {
    @State private var vm = EmailVerificationVM()
    
    var body: some View {
        BillingSectionCard {
            HStack(alignment: .top, spacing: 12) {
                BigGlassyIcon("envelope.badge", tint: .orange)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Verify your email")
                        .subheadline(.semibold)
                    
                    Text("We sent a link to your email. Hosting, payments and support unlock after you open it")
                        .footnote()
                        .secondary()
                }
            }
            
            Text("Can't find it? Check your Spam folder")
                .footnote()
                .secondary()
            
            EmailVerificationResendButton()
        }
        .environment(vm)
    }
}

#Preview {
    EmailVerificationCard()
        .padding()
        .darkSchemePreferred()
}
