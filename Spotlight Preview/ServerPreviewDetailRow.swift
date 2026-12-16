import SwiftUI

struct ServerPreviewDetailRow: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let value: String
    private let monospaced: Bool
    
    init(_ title: LocalizedStringKey, systemImage: String, value: String, monospaced: Bool = false) {
        self.title = title
        self.systemImage = systemImage
        self.value = value
        self.monospaced = monospaced
    }
    
    var body: some View {
        LabeledContent {
            Text(value)
                .monospaced(monospaced)
                .lineLimit(1)
                .truncationMode(.middle)
        } label: {
            Label(title, systemImage: systemImage)
        }
        .padding(.vertical, 12)
    }
}
