import SwiftUI

struct AgentChatMessageImageView: View {
    @Environment(AgentChatVM.self) private var vm
    
    let image: AgentChatMessageImage

    @State private var cgImage: CGImage?
    @State private var file: AgentChatAttachmentFile?
    @State private var loadingFailed = false

    var body: some View {
        Group {
            if let cgImage {
                Image(decorative: cgImage, scale: 1)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 24))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .contentShape(.contextMenuPreview, .rect(cornerRadius: 24))
                    .contextMenu {
                        if let file {
                            AgentChatAttachmentMenu(file: file, cgImage: cgImage)
                        }
                    }
            } else if loadingFailed {
                ContentUnavailableView("Image unavailable", systemImage: "photo.badge.exclamationmark")
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minHeight: 80, maxHeight: 240, alignment: .trailing)
        .task(id: image.url) {
            do {
                let data = try await image.loadData(chat: vm.chatID)
                cgImage = agentChatCGImage(from: data)
                file = AgentChatAttachmentFile(name: image.name, contentType: image.contentType, data: data)
                loadingFailed = cgImage == nil
            } catch {
                loadingFailed = true
            }
        }
        .accessibilityLabel(image.name)
    }
}
