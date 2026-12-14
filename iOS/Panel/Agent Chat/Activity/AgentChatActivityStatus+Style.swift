import SwiftUI

extension AgentChatActivityStatus {
    var color: Color {
        switch self {
        case .info: .secondary
        case .completed: .teal
        case .pendingApproval: .yellow
        case .rejected: .gray
        case .error: .red
        }
    }
    
    var label: String? {
        switch self {
        case .pendingApproval: String(localized: "Waiting")
        case .rejected: String(localized: "Rejected")
        case .error: String(localized: "Failed")
        case .info, .completed: nil
        }
    }
}
