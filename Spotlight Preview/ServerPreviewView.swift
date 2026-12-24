import SwiftUI
import Calagopus

struct ServerPreviewView: View {
    let server: CalagopusServer?
    
    var body: some View {
        if let server {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ServerPreviewHeader(server: server)
                    
                    ServerPreviewLimits(limits: server.limits)
                    
                    ServerPreviewDetails(server: server)
                }
                .padding()
            }
            .scrollIndicators(.hidden)
        } else {
            ContentUnavailableView(
                "Server not found",
                systemImage: "server.rack",
                description: Text("Open \(Brand.name) to refresh your servers")
            )
        }
    }
}
