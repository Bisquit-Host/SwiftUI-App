import ScrechKit

struct ServerPreviewBadge: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let tint: Color
    
    init(_ title: LocalizedStringKey, systemImage: String, tint: Color) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
    }
    
    var body: some View {
        Label(title, systemImage: systemImage)
            .caption()
            .bold()
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tint.opacity(0.15), in: .capsule)
    }
}
