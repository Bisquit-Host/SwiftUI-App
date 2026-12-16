import Calagopus
import OSLog

enum SpotlightServerCache {
    private static let suiteName = "group.Bisquit-host"
    private static let key = "servers"
    
    static func server(id: String) -> CalagopusServer? {
        guard
            let storage = UserDefaults(suiteName: suiteName),
            let data = storage.data(forKey: key)
        else {
            return nil
        }
        
        do {
            let servers = try BigAssDecoder.decode([CalagopusServer].self, from: data)
            return servers.first { $0.id == id }
        } catch {
            Logger().error("Error loading cached servers for Spotlight preview: \(error)")
            return nil
        }
    }
}
