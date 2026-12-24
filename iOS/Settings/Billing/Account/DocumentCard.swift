import SwiftUI
import SafariCover

struct DocumentCard: View {
    @State private var showSafari = false
    
    private let title: LocalizedStringKey
    private let icon: String
    private let url: String
    
    init(_ title: LocalizedStringKey, icon: String, url: String) {
        self.title = title
        self.icon = icon
        self.url = url
    }
    
    var body: some View {
        GlassyActionCard(title, icon: icon, actionIcon: nil, tint: .blue) {
            showSafari = true
        }
        .safariCover($showSafari, url: url)
    }
}

#Preview {
    DocumentCard("Privacy Policy", icon: "hand.raised", url: Endpoint.bisquitPrivacy)
        .padding()
        .darkSchemePreferred()
}
