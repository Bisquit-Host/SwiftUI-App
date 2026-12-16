import ScrechKit
import BisquitoNet

struct CreateTicketTopicList: View {
    @Environment(TicketListVM.self) private var vm
    
    var body: some View {
        List {
            Section {
                ForEach(vm.topics) {
                    NavigationLink($0.title, value: $0)
                }
                
                NavigationLink("Other question") {
                    CreateTicketSheet()
                }
            }
        }
        .navigationTitle("New Ticket")
        .navigationDestination(for: SupportTopicDTO.self) {
            CreateTicketTopicStep($0)
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    vm.showCreateSheet = false
                }
                .tint(.red)
            }
        }
    }
}
