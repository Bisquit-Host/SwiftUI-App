import OSLog
import BisquitoNet

@Observable
final class SBPBindingVM {
    private(set) var binding: SBPBinding?
    private(set) var isLoading = false
    private(set) var errorMessage: LocalizedStringResource?
    
    func start() async {
        guard !isLoading, let accessToken = accessToken() else { return }
        
        isLoading = true
        errorMessage = nil
        binding = nil
        defer { isLoading = false }
        
        do {
            binding = try await PaymentMethodsAPI(accessToken: accessToken).startSBPBinding()
        } catch {
            guard !SystemAlert.isCancellation(error) else { return }
            
            errorMessage = "The QR code couldn't be loaded"
            Logger().error("Failed to start SBP binding: \(error.localizedDescription)")
        }
    }
    
    /// Polls until the bank links or declines the account, or the request expires
    func waitForBank() async -> SBPBindingState? {
        guard let binding, let accessToken = accessToken() else { return nil }
        
        let api = PaymentMethodsAPI(accessToken: accessToken)
        
        while !Task.isCancelled {
            do {
                try await Task.sleep(for: .seconds(3))
                let state = try await api.sbpBindingState(binding.requestKey)
                
                switch state.status {
                case .pending:
                    continue
                    
                case .linked:
                    return state
                    
                case .declined:
                    fail("Your bank declined the link")
                    return nil
                }
            } catch let error as BillingAPIError where (400..<500).contains(error.statusCode) && error.statusCode != 429 {
                fail("The link could not be completed")
                return nil
            } catch {
                // The connection often drops while the bank app is open
                Logger().error("Failed to check SBP binding: \(error.localizedDescription)")
            }
        }
        
        return nil
    }
    
    private func fail(_ message: LocalizedStringResource) {
        binding = nil
        errorMessage = message
    }
}
