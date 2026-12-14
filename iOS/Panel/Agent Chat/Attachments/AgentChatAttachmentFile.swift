import SwiftUI
import UniformTypeIdentifiers

/// A downloaded chat attachment that keeps its name and type when shared
struct AgentChatAttachmentFile: Transferable {
    let name: String
    let contentType: UTType
    let data: Data
    
    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .image) {
            $0.data
        }
        .suggestedFileName { $0.name }
    }
}
