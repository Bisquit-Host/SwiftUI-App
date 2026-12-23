import ScrechKit

struct ImageProvenanceBadge: View {
    private let title: LocalizedStringKey
    private let image: ImageResource

    init(_ title: LocalizedStringKey, image: ImageResource) {
        self.title = title
        self.image = image
    }

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(image)
                .imageScale(.large)
        }
        .footnote()
        .padding(.horizontal)
        .padding(.vertical, 8)
#if !os(visionOS)
        .glassEffect(in: .capsule)
#endif
    }
}
