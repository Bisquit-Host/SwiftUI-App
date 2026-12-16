import Foundation
import Calagopus

@Observable
final class ServerListVM {
    // MARK: - CalagopusNet
    private(set) var servers: [CalagopusServer] = []
    
    // MARK: - Sheets / Alerts
    var sheetDiscover = false
    var sheetAgentChat = false
    var showBilling = false
    
    // MARK: - Search
    var searchField = ""
    
    var selectedServer: CalagopusServer?
    
    var hasFrozenServers: Bool {
        servers.contains {
            $0.isSuspended
        }
    }
    
    var filteredServers: [CalagopusServer] {
        servers.filter {
            let matchesName = searchField.isEmpty        || $0.name.localizedStandardContains(searchField)
            let matchesDescription = searchField.isEmpty || ($0.description ?? "").localizedStandardContains(searchField)
            
            return matchesName || matchesDescription
        }
    }
    
    /// Shared with the Spotlight Preview extension
    private var serverCache: UserDefaults {
        UserDefaults(suiteName: "group.Bisquit-host") ?? .standard
    }
    
    /// Loads server list array from the app group
    func loadCachedServers() {
        if let loadedServers = serverCache.serverAttributesArray(forKey: "servers") {
            servers = loadedServers
        }
    }
    
    /// Saves server list array to the app group
    private func cacheServers() {
        serverCache.setServerAttributesArray(servers, forKey: "servers")
    }
    
    func fetchServers(_ isAdmin: Bool = false, searchPrompt: String? = nil) async {
        do {
            let model = try await CalagopusNet.client().servers(search: searchPrompt, other: isAdmin)
            servers = model.data
            
            if searchPrompt == nil {
                cacheServers()
                
#if canImport(CoreSpotlight)
                await indexItems(servers)
#endif
                
            }
        } catch {
            SystemAlert.error(error)
        }
    }
}
