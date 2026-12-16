import Foundation

nonisolated struct BillingPanelLink: Decodable, Sendable {
    let url: String
    
    /// Calagopus server UUID taken from `<panel>/server/<uuid>`
    var serverID: String? {
        guard let components = URL(string: url)?.pathComponents,
              let index = components.lastIndex(of: "server"),
              components.indices.contains(index + 1)
        else {
            return nil
        }
        
        let id = components[index + 1]
        return id.isEmpty ? nil : id
    }
}
