import OSLog
import BisquitoNet

@Observable
final class SubscriptionsVM {
    private(set) var products: [SubscriptionProduct]?
    private(set) var loadError: String?
    private(set) var isLoading = false
    
    /// Product a subscribe or auto-renew change is in flight for
    private(set) var submittingProduct: String?
    
    /// Opens the top-up sheet when a plan costs more than the balance
    var sheetTopup = false
    
    /// Users without operations only see in-app purchases
    private(set) var isAvailable = false
    
    /// One `orderId` per product and tier while a subscribe's outcome is unknown,
    /// so trying again replays that purchase instead of paying twice
    private var attempts: [String: String] = [:]
    
    func fetchAvailability() async {
        guard let accessToken = accessToken() else {
            isAvailable = false
            return
        }
        
        guard let operations = await fetchOperationsAPI(accessToken: accessToken, take: 1) else { return }
        isAvailable = !operations.isEmpty
    }
    
    func fetch() async {
        guard let accessToken = accessToken() else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            products = try await SubscriptionsAPI(accessToken: accessToken).catalog()
            loadError = nil
        } catch {
            guard !SystemAlert.isCancellation(error), !Task.isCancelled else { return }
            
            Logger().error("Failed to fetch subscriptions: \(error.localizedDescription)")
            loadError = Self.message(for: error)
        }
    }
    
    /// Charges the balance for one period
    func subscribe(product: String, tier: String) async -> Bool {
        guard submittingProduct == nil, let accessToken = accessToken() else { return false }
        
        let key = product + "/" + tier
        let orderId = attempts[key] ?? UUID().uuidString.lowercased()
        attempts[key] = orderId
        
        submittingProduct = product
        defer { submittingProduct = nil }
        
        do {
            products = try await SubscriptionsAPI(accessToken: accessToken).subscribe(product: product, tier: tier, orderId: orderId)
            attempts[key] = nil
            return true
        } catch {
            if !Self.isOutcomeUnknown(error) {
                attempts[key] = nil
            }
            
            guard !SystemAlert.isCancellation(error) else { return false }
            SystemAlert.error("Failed to subscribe", subtitle: Self.message(for: error))
            return false
        }
    }
    
    func setAutorenew(_ autorenew: Bool, product: String) async {
        guard submittingProduct == nil, let accessToken = accessToken() else { return }
        
        submittingProduct = product
        defer { submittingProduct = nil }
        
        do {
            products = try await SubscriptionsAPI(accessToken: accessToken).setAutorenew(autorenew, product: product)
            SystemAlert.done(autorenew ? "Auto-renew enabled" : "Auto-renew disabled")
        } catch {
            guard !SystemAlert.isCancellation(error) else { return }
            SystemAlert.error("Failed to update auto-renew", subtitle: Self.message(for: error))
        }
    }
    
    /// Backend messages are already in the account language
    private static func message(for error: Error) -> String {
        if let billingError = (error as? BillingAPIError)?.billingError {
            return billingError.detail.isEmpty ? billingError.title : billingError.detail
        }
        
        return error.localizedDescription
    }
    
    /// No HTTP answer or a server failure: the charge may have gone through
    private static func isOutcomeUnknown(_ error: Error) -> Bool {
        guard let apiError = error as? BillingAPIError else { return true }
        return apiError.statusCode >= 500
    }
}
