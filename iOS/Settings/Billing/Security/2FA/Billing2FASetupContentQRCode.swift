import SwiftUI
import BisquitoNet

struct Billing2FASetupContentQRCode: View {
    private let setup: Billing2FASetupResponse
    
    init(_ setup: Billing2FASetupResponse) {
        self.setup = setup
    }
    
    var body: some View {
        if let qr = QRCodeGenerator.image(for: setup.url) {
            Image(uiImage: qr)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 240)
                .clipShape(.rect(cornerRadius: 12))
                .padding(32)
                .accessibilityLabel("2FA setup QR code")
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

//#Preview {
//    Billing2FASetupContentQRCode()
//        .darkSchemePreferred()
//}
