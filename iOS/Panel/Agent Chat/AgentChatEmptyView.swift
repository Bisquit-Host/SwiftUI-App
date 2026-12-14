import SwiftUI

struct AgentChatEmptyView: View {
    var body: some View {
        ContentUnavailableView {
            Label {
                Text("Ask anything")
            } icon: {
                Image(systemName: "siri")
                    .foregroundStyle(.orange.gradient)
            }
        }
    }
}

#Preview {
    AgentChatEmptyView()
}
