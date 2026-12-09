import SwiftUI
import BisquitoNet

/// Uses the same provider logos as top-ups
struct PaymentMethodIconView: View {
    private let method: PaymentMethod
    private let size: CGFloat
    
    init(_ method: PaymentMethod, size: CGFloat = 32) {
        self.method = method
        self.size = size
    }
    
    var body: some View {
        if method.isSBP {
            SBPLogoView(size: size)
        } else if let image {
            Image(image)
                .resizable()
                .frame(width: size, height: size)
                .clipShape(.rect(cornerRadius: 8))
                .accessibilityHidden(true)
        } else {
            GlassyIcon("creditcard.fill", tint: .secondary, size: size)
                .accessibilityHidden(true)
        }
    }
    
    private var image: ImageResource? {
        if method.isTBank {
            return .tbank
        }
        
        return method.gatewayId.lowercased() == "stripe" ? .stripe : nil
    }
}
