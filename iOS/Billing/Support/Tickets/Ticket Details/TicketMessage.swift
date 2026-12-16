import ScrechKit
import BisquitoNet

struct TicketMessage: View {
    let message: SupportMessageDTO
    let isCurrentUser: Bool
    var onMediaTap: (String) -> Void = { _ in }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isCurrentUser {
                Spacer(minLength: 40)
            } else {
                TicketCardAvatar(message.user)
            }

            bubble

            if !isCurrentUser {
                Spacer(minLength: 40)
            }
        }
    }

    private var bubbleBackground: Color {
        isCurrentUser ? Color.accentColor.opacity(0.5) : Color.secondary.opacity(0.08)
    }

    private var metadata: Text {
        let time = Text(timeSinceISO(message.createdAt))

        guard !isCurrentUser else { return time }
        return Text("\(message.user.name) • \(time)")
    }

    private func linkified(_ text: String) -> AttributedString {
        var attributed = AttributedString(text)
        
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return attributed
        }
        
        let range = NSRange(text.startIndex..., in: text)
        
        for match in detector.matches(in: text, range: range) {
            guard
                let url = match.url,
                let textRange = Range(match.range, in: text),
                let attributedRange = Range(textRange, in: attributed)
            else { continue }
            
            attributed[attributedRange].link = url
            attributed[attributedRange].underlineStyle = .single
        }
        
        return attributed
    }
    
    private var bubble: some View {
        let text = message.message ?? ""
        let media = message.media ?? []

        return VStack(alignment: .leading, spacing: 4) {
            if !text.isEmpty || !media.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    if !text.isEmpty {
                        Text(linkified(text))
                            .multilineTextAlignment(.leading)
                            .textSelection(.enabled)
                    }

                    if !media.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(media, id: \.self) { item in
                                Button {
                                    onMediaTap(item)
                                } label: {
                                    Label(item.replacing("media/tickets/", with: ""), systemImage: "paperclip")
                                        .caption()
                                        .lineLimit(1)
                                        .labelIconToTitleSpacing(5)
                                }
                                .buttonStyle(.plain)
                                .caption()
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
            }

            metadata
                .caption2()
                .tertiary()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .clipShape(.rect(cornerRadius: 20))
#if !os(visionOS)
        .glassEffect(.regular.tint(bubbleBackground), in: .rect(cornerRadius: 20))
#endif
    }
}
