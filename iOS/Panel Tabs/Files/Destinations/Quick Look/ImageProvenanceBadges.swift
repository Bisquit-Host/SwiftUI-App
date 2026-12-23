import SwiftUI

struct ImageProvenanceBadges: View {
    private let provenance: ImageProvenance

    init(_ provenance: ImageProvenance) {
        self.provenance = provenance
    }

    var body: some View {
        VStack {
            if provenance.hasAITag {
                ImageProvenanceBadge("Tagged as AI", image: .customSparkleShield)
                    .transition(.opacity)
            }
        }
        .padding()
        .allowsHitTesting(false)
    }
}

#Preview {
    ImageProvenanceBadges(ImageProvenance(hasAITag: true))
        .darkSchemePreferred()
}
