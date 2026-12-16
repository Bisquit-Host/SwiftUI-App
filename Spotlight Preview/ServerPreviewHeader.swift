import ScrechKit
import Calagopus

struct ServerPreviewHeader: View {
    let server: CalagopusServer
    
    private var description: String? {
        guard let description = server.description?.trimmingCharacters(in: .whitespacesAndNewlines), !description.isEmpty else {
            return nil
        }
        
        return description
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(server.name)
                .title()
                .bold()
            
            Label(server.egg.name, systemImage: "gamecontroller")
                .headline()
                .foregroundStyle(.secondary)
            
            if let description {
                Text(description)
                    .subheadline()
                    .foregroundStyle(.secondary)
            }
            
            ServerPreviewBadges(server: server)
        }
    }
}
