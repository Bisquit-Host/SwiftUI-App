import SwiftUI

struct CreateTicketTopicContentSection: View {
    private let content: String
    
    init(_ content: String) {
        self.content = content
    }
    
    var body: some View {
        Section {
            Text(AgentChatMarkdown.render(content))
                .textSelection(.enabled)
        }
    }
}
