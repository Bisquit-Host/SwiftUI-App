import SwiftUI
import BisquitoNet

@Observable
final class TicketListVM {
    var tickets: [SupportTicketWithLastMessageDTO] = []
    var isLoading = false
    var showClosed = false
    var showCreateSheet = false
    var alertTooManyTickets = false
    var closingTicketIds: Set<Int> = []
    var topics: [SupportTopicDTO] = []
    
    private var fetchGeneration = 0
    
    func createNewTicket() {
        let totalCount = tickets.filter {
            $0.ticket.status == .new || $0.ticket.status == .awaitingUser || $0.ticket.status == .awaitingAdmin
        }.count
        
        if totalCount >= 2 {
            alertTooManyTickets = true
        } else {
            showCreateSheet = true
        }
    }
    
    func fetchTickets() async {
        guard let accessToken = accessToken() else { return }
        
        fetchGeneration += 1
        let generation = fetchGeneration
        let includesClosedTickets = showClosed
        
        isLoading = true
        defer {
            if generation == fetchGeneration {
                isLoading = false
            }
        }
        
        let fetchedTickets: [SupportTicketWithLastMessageDTO]? = await fetchTicketsAPI(
            showClosed: includesClosedTickets,
            accessToken: accessToken,
            emptyResponse: [],
            onBillingError: { [weak self] title, subtitle in
                guard let self, generation == fetchGeneration else { return }
                guard subtitle != URLError(.cancelled).localizedDescription else { return }
                
                SystemAlert.error(title, subtitle: subtitle)
            }
        )
        
        guard generation == fetchGeneration, includesClosedTickets == showClosed else { return }
        guard let fetchedTickets else { return }
        
        withAnimation {
            tickets = fetchedTickets
        }
    }
    
    func fetchTopics() async {
        guard let accessToken = accessToken() else { return }
        
        guard let fetchedTopics = await fetchSupportTopicsAPI(
            accessToken: accessToken,
            onBillingError: SystemAlert.error
        ) else { return }
        
        topics = fetchedTopics
            .filter(\.enabled)
            .sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func createTicket(_ title: String, message: String, attachments: [PendingAttachment], requiresMessage: Bool = true) async -> Int? {
        guard let accessToken = accessToken() else { return nil }
        
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty, !requiresMessage || !trimmedMessage.isEmpty else {
            SystemAlert.error("Title and message required")
            return nil
        }
        
        if attachments.count > 5 {
            SystemAlert.error("Max 5 files", subtitle: "Please remove extra attachments")
            return nil
        }
        
        if let oversized = attachments.first(where: { $0.isTooLarge }) {
            let sizeString = AttachmentLimits.readableSize(for: oversized.data.count)
            let limitString = AttachmentLimits.readableSize(for: AttachmentLimits.maxBytes)
            
            SystemAlert.error("File too large", subtitle: String(localized: "\(oversized.filename) is \(sizeString). Max \(limitString) per file"))
            return nil
        }
        
        let mediaAttachments = attachments.map {
            TicketMediaUpload(filename: $0.filename, contentType: $0.contentType, data: $0.data)
        }
        
        let response: CreateSupportTicketResponse? = await createTicketAPI(
            title: trimmedTitle,
            message: trimmedMessage,
            attachments: mediaAttachments,
            accessToken: accessToken,
            onBillingError: SystemAlert.error
        )
        
        return response?.id
    }
    
    func closeTicket(_ ticket: SupportTicketDTO) async -> Bool {
        guard let accessToken = accessToken() else { return false }
        guard ticket.status != .closed, !closingTicketIds.contains(ticket.id) else { return false }
        
        closingTicketIds.insert(ticket.id)
        defer {
            closingTicketIds.remove(ticket.id)
        }
        
        let response: CloseSupportTicketResponse? = await closeTicketAPI(
            ticketId: ticket.id,
            accessToken: accessToken,
            onBillingError: SystemAlert.error
        )
        
        guard response?.ok == true else { return false }
        
        let closedTicket = SupportTicketDTO(
            id: ticket.id,
            title: ticket.title,
            status: .closed,
            userId: ticket.userId,
            createdAt: ticket.createdAt,
            updatedAt: Date()
        )
        
        if showClosed {
            updateTicket(closedTicket)
        } else {
            tickets.removeAll { $0.id == ticket.id }
        }
        
        return true
    }
    
    func isClosingTicket(_ ticket: SupportTicketDTO) -> Bool {
        closingTicketIds.contains(ticket.id)
    }
    
    private func updateTicket(_ ticket: SupportTicketDTO) {
        guard let index = tickets.firstIndex(where: { $0.id == ticket.id }) else { return }
        
        tickets[index] = SupportTicketWithLastMessageDTO(
            ticket: ticket,
            lastMessage: tickets[index].lastMessage
        )
    }
}
