import Foundation

extension CloudServiceHistoryItem {
    /// VMmanager task name shown as a localized action, e.g. `host_start` -> "Server started"
    var localizedType: String {
        switch type {
        case "host_create": String(localized: "Server created")
        case "host_delete": String(localized: "Server deleted")
        case "host_start": String(localized: "Server started")
        case "host_stop": String(localized: "Server stopped")
        case "host_restart": String(localized: "Server restarted")
        case "host_reinstall": String(localized: "Server reinstalled")
        case "host_change_params": String(localized: "Parameters changed")
        case "host_migrate": String(localized: "Server migrated")
        case "host_clone": String(localized: "Server cloned")
        case "change_password": String(localized: "Password changed")
        case "ip_allocate": String(localized: "IP added")
        case "ip_delete": String(localized: "IP removed")
        case "iso_mount": String(localized: "ISO mounted")
        case "iso_unmount": String(localized: "ISO unmounted")
        default: Self.readableType(type)
        }
    }
    
    /// Fallback for task names without a translation: `host_resize_disk` -> "Resize disk"
    private static func readableType(_ type: String) -> String {
        var words = type
            .split(separator: "_")
            .map(String.init)
        
        if words.count > 1, words.first == "host" {
            words.removeFirst()
        }
        
        let text = words
            .map { $0 == "ip" || $0 == "iso" ? $0.uppercased() : $0 }
            .joined(separator: " ")
        
        guard let first = text.first else { return type }
        
        return first.uppercased() + text.dropFirst()
    }
}
