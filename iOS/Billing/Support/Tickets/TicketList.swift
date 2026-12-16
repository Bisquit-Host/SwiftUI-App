import SwiftUI

struct TicketList: View {
    @Environment(TicketListVM.self) private var vm
    
    @AppStorage("show_closed_tickets") private var showClosed = false
    
    var body: some View {
        @Bindable var vm = vm
        
        List {
            Section {
                Toggle("Show closed tickets", isOn: $showClosed)
            }
            
            if !vm.tickets.isEmpty {
                Section("Tickets") {
                    ForEach(vm.tickets) {
                        TicketCard($0)
                    }
                }
            }
        }
        .overlay {
            if vm.tickets.isEmpty {
                if vm.isLoading {
                    ProgressView()
                } else {
                    ContentUnavailableView("No tickets yet", systemImage: "text.bubble")
                }
            }
        }
        .navigationTitle("Support")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New", systemImage: "plus", action: vm.createNewTicket)
            }
        }
        .refreshable {
            await fetchTickets()
        }
        .task(id: showClosed) {
            await fetchTickets()
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                await fetchTickets()
            }
        }
        .alert("Too many open tickets", isPresented: $vm.alertTooManyTickets) {
            Button("Okay") {}
        } message: {
            Text("You already have 2 open tickets")
        }
        .sheet($vm.showCreateSheet) {
            NavigationStack {
                CreateTicketSheet()
                    .environment(vm)
            }
        }
    }
    
    // The dashboard shares this VM and resets the filter, so the saved value is applied before every fetch
    private func fetchTickets() async {
        vm.showClosed = showClosed
        await vm.fetchTickets()
    }
}

#Preview {
    NavigationStack {
        List {
            TicketList()
        }
    }
    .environment(TicketListVM())
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
