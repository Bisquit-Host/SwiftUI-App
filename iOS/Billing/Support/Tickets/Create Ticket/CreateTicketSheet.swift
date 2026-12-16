import ScrechKit
import BisquitoNet

struct CreateTicketSheet: View {
    @Environment(TicketListVM.self) private var vm
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var message = ""
    @State private var attachments: [PendingAttachment] = []

    private let purpose: CreateTicketPurpose
    private let topic: SupportTopicDTO?

    init(_ purpose: CreateTicketPurpose = .standard, topic: SupportTopicDTO? = nil) {
        self.purpose = purpose
        self.topic = topic
        _title = State(initialValue: topic?.title ?? purpose.initialTitle)
    }

    private var messageHeader: String {
        topic?.inputLabel ?? String(localized: "Message")
    }

    var body: some View {
        Form {
            if let topic, !topic.content.isEmpty {
                CreateTicketTopicContentSection(topic.content)
            }

            if purpose.showsTitleSection && topic == nil {
                Section("Title") {
                    TextField("Brief summary", text: $title)
                }
            }

            Section(messageHeader) {
                TextEditor(text: $message)
                    .frame(minHeight: 160)
            }

            CreateTicketSheetAttachments($attachments, isOptional: purpose.areAttachmentsOptional)
            CreateTicketSheetFilePicker($attachments, isOptional: purpose.areAttachmentsOptional)
        }
        .navigationTitle(topic.map { Text($0.title) } ?? Text(purpose.navigationTitle))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark", action: close)
                    .tint(.red)
            }

            ToolbarItem(placement: .confirmationAction) {
                AsyncButton(action: createTicket) {
                    Label("Create", systemImage: "checkmark")
                }
                .disabled(
                    title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    (purpose.isMessageRequired && message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                )
            }
        }
    }

    private func createTicket() async {
        if let _ = await vm.createTicket(
            title,
            message: message,
            attachments: attachments,
            requiresMessage: purpose.isMessageRequired
        ) {
            close()
            await vm.fetchTickets()
        }
    }
    
    // Pushed template steps only pop on dismiss, so the sheet flag closes the whole flow
    private func close() {
        vm.showCreateSheet = false
        dismiss()
    }
}
