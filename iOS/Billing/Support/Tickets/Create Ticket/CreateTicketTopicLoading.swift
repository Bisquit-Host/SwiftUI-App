import ScrechKit

struct CreateTicketTopicLoading: View {
    @Environment(TicketListVM.self) private var vm
    
    var body: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("New Ticket")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SFButton("xmark") {
                        vm.showCreateSheet = false
                    }
                    .tint(.red)
                }
            }
    }
}
