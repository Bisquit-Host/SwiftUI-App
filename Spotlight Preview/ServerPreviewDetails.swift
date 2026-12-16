import SwiftUI
import Calagopus

struct ServerPreviewDetails: View {
    let server: CalagopusServer
    
    private var address: String? {
        guard let allocation = server.allocation else {
            return nil
        }
        
        return "\(allocation.ipAlias ?? allocation.ip):\(allocation.port)"
    }
    
    private var location: String {
        [server.locationFlag, server.locationName]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if let address {
                ServerPreviewDetailRow("Address", systemImage: "network", value: address, monospaced: true)
                
                Divider()
            }
            
            ServerPreviewDetailRow("Location", systemImage: "mappin.and.ellipse", value: location)
            
            Divider()
            
            ServerPreviewDetailRow("Created", systemImage: "calendar", value: server.created.formatted(date: .abbreviated, time: .omitted))
        }
        .padding(.horizontal)
        .background(.fill.tertiary, in: .rect(cornerRadius: 16))
    }
}
