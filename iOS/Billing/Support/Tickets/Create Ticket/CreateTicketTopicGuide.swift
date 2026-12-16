import SwiftUI
import BisquitoNet

/// Deflection template: content only, no ticket can be opened from it
struct CreateTicketTopicGuide: View {
    @Environment(TicketListVM.self) private var vm
    
    private let topic: SupportTopicDTO
    
    init(_ topic: SupportTopicDTO) {
        self.topic = topic
    }
    
    var body: some View {
        Form {
            CreateTicketTopicContentSection(topic.content)
        }
        .navigationTitle(topic.title)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") {
                    vm.showCreateSheet = false
                }
            }
        }
    }
}
