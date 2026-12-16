import ScrechKit
import BisquitoNet

struct TicketDetails: View {
    @State private var vm: TicketDetailsVM
    
    init(_ ticket: SupportTicketDTO) {
        _vm = State(initialValue: TicketDetailsVM(ticket))
    }
    
    @State private var selectedMedia: String? = nil
    @State private var isMediaPresented = false
    @State private var alertCloseTicket = false
    @State private var attachments: [PendingAttachment] = []
    @FocusState private var isComposerFocused: Bool
    
    var body: some View {
        TicketMessageList($selectedMedia) {
            isComposerFocused = false
        }
#if !os(visionOS)
        .scrollDismissesKeyboard(.interactively)
#endif
        .onTapGesture {
            isComposerFocused = false
        }
        .safeAreaInset(edge: .bottom) {
            TicketMessageComposer(
                text: $vm.composerText,
                attachments: $attachments,
                isSending: vm.isSending,
                isFocused: $isComposerFocused,
                placeholder: vm.ticket.status == .closed ? "Send a message to reopen" : "Type here..."
            ) {
                let submittedAttachments = attachments
                let success = await vm.sendMessage(attachments: submittedAttachments)
                
                if success {
                    let submittedIDs = Set(submittedAttachments.map(\.id))
                    attachments.removeAll { submittedIDs.contains($0.id) }
                }
            }
        }
        .navigationTitle(vm.ticket.title)
        .navSubtitle("#\(vm.ticket.id) • \(vm.ticket.status.loc)" as String)
        .navigationBarTitleDisplayMode(.inline)
        .environment(vm)
        .task {
            vm.start()
        }
        .onDisappear {
            vm.stop()
        }
        .onChange(of: selectedMedia) { _, newValue in
            isMediaPresented = newValue != nil
        }
        .toolbar {
            if vm.ticket.status != .closed {
                ToolbarItem {
                    Menu {
                        Button("Close Ticket", role: .destructive) {
                            alertCloseTicket = true
                        }
                        .disabled(vm.isClosing)
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
        }
        .alert("Close this ticket?", isPresented: $alertCloseTicket) {
            AsyncButton("Close Ticket", role: .destructive) {
                attachments = []
                _ = await vm.closeTicket()
            }
        } message: {
            Text("You will not be able to send more messages in this ticket")
        }
        .fullScreenCover(isPresented: $isMediaPresented, onDismiss: { selectedMedia = nil }) {
            NavigationStack {
                if let media = selectedMedia {
                    SupportMedia(mediaPath: media) {
                        selectedMedia = nil
                    }
                } else {
                    Color.clear
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TicketDetails(.init(id: 1, title: "Example issue", status: .new, userId: 1, createdAt: Date(), updatedAt: Date()))
    }
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
