import SwiftUI

struct PaymentCardBackgroundView: View {
    let style: PaymentCardStyle
    
    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
    
    var body: some View {
        shape
            .fill(LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                shape
                    .strokeBorder(.white.opacity(0.2), lineWidth: 1)
            }
    }
}
