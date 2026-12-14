import Foundation

/// The panel page an MCP client sends the browser to for consent
enum AgentMCPAuthorizationURL {
    static let consentPath = "/extensions/dev.yolki.serveragent/oauth/authorize"
    
    static func requestID(from url: URL) -> String? {
        guard url.path().hasSuffix(consentPath),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let requestID = components.queryItems?.first(where: { $0.name == "request_id" })?.value,
              !requestID.isEmpty else {
            return nil
        }
        
        return requestID
    }
}
