import ScrechKit
import BisquitoNet

struct TicketCard: View {
    @Environment(TicketListVM.self) private var vm
    @State private var alertCloseTicket = false
    @State private var showsTicketDetails = false
    
    let ticket: SupportTicketWithLastMessageDTO
    
    init(_ ticket: SupportTicketWithLastMessageDTO) {
        self.ticket = ticket
    }
    
    var body: some View {
        Button {
            showsTicketDetails = true
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(ticket.ticket.title)
                        .headline()
                        .lineLimit(2)
                    
                    TicketCardLastMessage(ticket.lastMessage)
                }
                
                Spacer(minLength: 0)
                
                VStack(alignment: .trailing, spacing: 6) {
                    TicketCardStatus(ticket.ticket.status)
                    
                    if let lastMessage = ticket.lastMessage {
                        Text(timeSinceISO(lastMessage.createdAt))
                            .caption2()
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ticketCard")
        .navigationDestination(isPresented: $showsTicketDetails) {
            TicketDetails(ticket.ticket)
        }
        .contextMenu {
            if ticket.ticket.status != .closed {
                Button("Close Ticket", systemImage: "xmark", role: .destructive) {
                    alertCloseTicket = true
                }
                .disabled(vm.isClosingTicket(ticket.ticket))
            }
        }
        .alert("Close this ticket?", isPresented: $alertCloseTicket) {
            AsyncButton("Close Ticket", role: .destructive) {
                _ = await vm.closeTicket(ticket.ticket)
            }
        } message: {
            Text("You will not be able to send more messages in this ticket")
        }
    }
}
