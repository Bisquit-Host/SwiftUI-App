import Foundation

enum AgentChatActivityCategory: CaseIterable {
    case read, edit, command, search, other
    
    var systemImage: String {
        switch self {
        case .read: "eye"
        case .edit: "square.and.pencil"
        case .command: "apple.terminal"
        case .search: "globe"
        case .other: "wrench.and.screwdriver"
        }
    }
    
    func summary(_ count: Int) -> String {
        switch self {
        case .read: String(localized: "Read \(count) files")
        case .edit: String(localized: "Changed \(count) files")
        case .command: String(localized: "Ran \(count) commands")
        case .search: String(localized: "Searched the web \(count) times")
        case .other: String(localized: "Used \(count) tools")
        }
    }
}
