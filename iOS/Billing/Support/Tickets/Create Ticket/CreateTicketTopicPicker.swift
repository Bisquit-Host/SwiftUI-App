import ScrechKit
import BisquitoNet

/// Ticket templates fetched from the API; falls back to the free-form ticket when none are configured
struct CreateTicketTopicPicker: View {
    @Environment(TicketListVM.self) private var vm

    @State private var didLoad = false

    var body: some View {
        Group {
            if !didLoad && vm.topics.isEmpty {
                CreateTicketTopicLoading()
            } else if vm.topics.isEmpty {
                CreateTicketSheet()
            } else {
                CreateTicketTopicList()
            }
        }
        .task {
            await vm.fetchTopics()
            didLoad = true
        }
    }
}
