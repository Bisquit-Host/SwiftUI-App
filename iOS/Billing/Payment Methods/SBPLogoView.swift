import SwiftUI

/// The SBP logo from the billing frontend on a white tile
struct SBPLogoView: View {
    private let size: CGFloat
    
    init(size: CGFloat = 32) {
        self.size = size
    }
    
    var body: some View {
        Image(.sbp)
            .resizable()
            .scaledToFit()
            .padding(size * 0.15)
            .frame(width: size, height: size)
            .background(.white, in: .rect(cornerRadius: size / 4))
            .accessibilityHidden(true)
    }
}

#Preview {
    SBPLogoView()
}
