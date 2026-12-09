import OSLog
import BisquitoNet

@Observable
final class TBankCardBindingVM {
    private(set) var paymentURL: String?
    private(set) var isLoading = false
    private(set) var errorMessage: LocalizedStringResource?
    
    private var requestKey: String?
    
    /// Starts over, a bank page works only once
    func start() async -> Bool {
        guard !isLoading, let accessToken = accessToken() else { return false }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let binding = try await PaymentMethodsAPI(accessToken: accessToken).startTBankCardBinding()
            
            guard URL(string: binding.paymentUrl)?.scheme == "https" else {
                errorMessage = "The bank page couldn't be opened"
                return false
            }
            
            requestKey = binding.requestKey
            paymentURL = binding.paymentUrl
            return true
        } catch {
            guard !SystemAlert.isCancellation(error) else { return false }
            
            errorMessage = "The bank page couldn't be opened"
            Logger().error("Failed to start T-Bank card binding: \(error.localizedDescription)")
            return false
        }
    }
    
    /// The bank may need a few seconds after its page is closed
    func confirm(attempts: Int = 3) async -> PaymentMethod? {
        guard !isLoading, let requestKey, let accessToken = accessToken() else { return nil }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let api = PaymentMethodsAPI(accessToken: accessToken)
        
        do {
            for attempt in 1...attempts {
                do {
                    return try await api.confirmTBankCardBinding(requestKey)
                } catch let error as BillingAPIError where error.statusCode == 400 && attempt < attempts {
                    try await Task.sleep(for: .seconds(2))
                }
            }
        } catch {
            guard !SystemAlert.isCancellation(error) else { return nil }
            
            let isIncomplete = (error as? BillingAPIError)?.statusCode == 400
            errorMessage = isIncomplete ? "The bank hasn't confirmed the card yet" : "The card couldn't be checked"
            Logger().error("Failed to confirm T-Bank card binding: \(error.localizedDescription)")
        }
        
        return nil
    }
}
