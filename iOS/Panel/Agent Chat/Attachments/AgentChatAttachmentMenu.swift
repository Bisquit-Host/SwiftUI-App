import SwiftUI

struct AgentChatAttachmentMenu: View {
    let file: AgentChatAttachmentFile
    let cgImage: CGImage
    
    var body: some View {
        ShareLink(
            item: file,
            preview: SharePreview(file.name, image: Image(decorative: cgImage, scale: 1))
        ) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
        
        Button("Copy", systemImage: "doc.on.doc") {
            UIPasteboard.general.setData(file.data, forPasteboardType: file.contentType.identifier)
        }
    }
}
