import SwiftUI

struct TicketMessageComposer: View {
    @Binding var text: String
    @Binding var attachments: [PendingAttachment]
    var isSending: Bool
    var isFocused: FocusState<Bool>.Binding
    var placeholder: LocalizedStringKey = "Type here..."
    var onSend: () async -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            TicketMessageComposerAttachments($attachments)
            
            HStack(spacing: 8) {
                TicketMessageComposerPaperclip($attachments)
                
                TextField(placeholder, text: $text, axis: .vertical)
                    .focused(isFocused)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(minHeight: 44)
#if os(visionOS)
                    .background(.thinMaterial, in: .rect(cornerRadius: 22))
#else
                    .glassEffect(in: .rect(cornerRadius: 22))
#endif
                
                TicketMessageComposerSendButton(text: $text, attachments: $attachments, isSending: isSending, onSend: onSend)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .padding(.top, 8)
    }
}

#Preview {
    @Previewable @State var message = "Preview message"
    @Previewable @State var files: [PendingAttachment] = []
    @Previewable @FocusState var isFocused: Bool
    
    TicketMessageComposer(text: $message, attachments: $files, isSending: false, isFocused: $isFocused) {}
        .darkSchemePreferred()
}
