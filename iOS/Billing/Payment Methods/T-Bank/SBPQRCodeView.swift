import SwiftUI

struct SBPQRCodeView: View {
    private let image: UIImage?
    
    init(_ data: String) {
        image = QRCodeGenerator.image(for: data)
    }
    
    var body: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .interpolation(.none)
                .scaledToFit()
                .frame(maxWidth: 220)
                .clipShape(.rect(cornerRadius: 16))
                .accessibilityLabel("QR code for linking your bank account")
        }
    }
}
