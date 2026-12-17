import ScrechKit

struct DashboardTestAccessRequestView: View {
    @State private var ticketVM = TicketListVM()
    @State private var showsRequestGuidance = false
    
    var body: some View {
        @Bindable var ticketVM = ticketVM
        
        Button {
            showsRequestGuidance = true
        } label: {
            DashboardCardLabel(
                "Request test access",
                description: "Try a server for free before you buy",
                icon: "testtube.2",
                tint: .blue
            )
            .padding(10)
            .dashboardButtonCardBackground()
        }
        .buttonStyle(.plain)
        .alert("Request test access", isPresented: $showsRequestGuidance) {
            Button("Cancel", role: .cancel) {}
            AsyncButton("Continue", action: requestTestAccess)
        } message: {
            Text("In the message, mention which plan you want to test and which location")
        }
        .alert("Too many open tickets", isPresented: $ticketVM.alertTooManyTickets) {
            Button("Okay") {}
        } message: {
            Text("You already have 2 open tickets")
        }
        .sheet($ticketVM.showCreateSheet) {
            NavigationStack {
                CreateTicketSheet(.testAccess)
                    .environment(ticketVM)
            }
        }
    }
    
    private func requestTestAccess() async {
        await ticketVM.fetchTickets()
        ticketVM.createNewTicket()
    }
}

#Preview {
    DashboardTestAccessRequestView()
        .padding()
        .darkSchemePreferred()
}
