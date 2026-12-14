import ScrechKit

struct AgentChatQueuedMessages: View {
    @Environment(AgentChatVM.self) private var vm
    
    var body: some View {
        if !vm.queuedMessages.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(vm.queuedMessages.enumerated(), id: \.offset) { queued in
                    Label {
                        Text(queued.element.isEmpty ? String(localized: "Image") : queued.element)
                            .lineLimit(1)
                    } icon: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    .caption()
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.top, 4)
            .accessibilityLabel("Queued messages")
        }
    }
}
