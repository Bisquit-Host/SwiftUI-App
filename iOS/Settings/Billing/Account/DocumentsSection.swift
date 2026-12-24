import SwiftUI

struct DocumentsSection: View {
    var body: some View {
        BillingSectionCard("Documents") {
            DocumentCard("Privacy Policy", icon: "hand.raised", url: Endpoint.bisquitPrivacy)
            
            DocumentCard("Terms of Service", icon: "text.document", url: Endpoint.bisquitTerms)
            
            if let consent = Endpoint.bisquitConsent {
                DocumentCard("Data Processing Consent", icon: "checkmark.shield", url: consent)
            }
        }
    }
}

#Preview {
    DocumentsSection()
        .padding()
        .darkSchemePreferred()
}
