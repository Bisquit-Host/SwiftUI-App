import Foundation
import Calagopus

@Observable
final class AgentMCPAuthorizationVM {
    private(set) var request: CalagopusAgentOAuthRequest?
    private(set) var submitting: AgentMCPAuthorizationDecision?
    private(set) var errorMessage: String?
    var isPresented = false
    
    private var requestID: String?
    
    var panelHost: String {
        (try? CalagopusClientFactory.client().baseURL.host()) ?? ""
    }
    
    /// Opens the consent sheet when the URL is an MCP authorization request
    @discardableResult
    func handle(_ url: URL) -> Bool {
        guard let requestID = AgentMCPAuthorizationURL.requestID(from: url) else {
            return false
        }
        
        self.requestID = requestID
        request = nil
        errorMessage = nil
        submitting = nil
        isPresented = true
        
        Task {
            await load(requestID: requestID)
        }
        
        return true
    }
    
    func finish(_ decision: AgentMCPAuthorizationDecision) async -> URL? {
        guard let requestID, submitting == nil else { return nil }
        
        submitting = decision
        errorMessage = nil
        defer {
            submitting = nil
        }
        
        do {
            let client = try CalagopusClientFactory.client()
            
            let redirectURL = switch decision {
            case .approve: try await client.approveAgentOAuthRequest(id: requestID)
            case .deny: try await client.denyAgentOAuthRequest(id: requestID)
            }
            
            clear()
            return redirectURL
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
    
    func cancel() {
        clear()
    }
    
    private func load(requestID: String) async {
        do {
            let request = try await CalagopusClientFactory.client().agentOAuthRequest(id: requestID)
            guard self.requestID == requestID else { return }
            
            self.request = request
        } catch {
            guard self.requestID == requestID else { return }
            
            errorMessage = error.localizedDescription
        }
    }
    
    private func clear() {
        requestID = nil
        request = nil
        isPresented = false
    }
}
