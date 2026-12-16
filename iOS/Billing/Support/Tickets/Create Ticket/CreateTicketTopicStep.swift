import SwiftUI
import BisquitoNet

struct CreateTicketTopicStep: View {
    private let topic: SupportTopicDTO
    
    init(_ topic: SupportTopicDTO) {
        self.topic = topic
    }
    
    var body: some View {
        if !topic.allowTicket {
            CreateTicketTopicGuide(topic)
        } else if topic.inputType == .package {
            CreateTicketPackageForm(topic)
        } else {
            CreateTicketSheet(topic: topic)
        }
    }
}
