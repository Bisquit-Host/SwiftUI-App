import SwiftUI
import Calagopus

struct ServerPreviewBadges: View {
    let server: CalagopusServer
    
    var body: some View {
        HStack {
            if server.isSuspended {
                ServerPreviewBadge("Suspended", systemImage: "snowflake", tint: .red)
            }
            
            if server.isTransferring {
                ServerPreviewBadge("Transferring", systemImage: "arrow.left.arrow.right", tint: .orange)
            }
            
            if server.nodeMaintenanceEnabled {
                ServerPreviewBadge("Maintenance", systemImage: "wrench.and.screwdriver", tint: .yellow)
            }
        }
    }
}
