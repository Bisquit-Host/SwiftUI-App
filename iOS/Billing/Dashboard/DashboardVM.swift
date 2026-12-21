import Foundation
import BisquitoNet

@Observable
final class DashboardVM {
    var user: BillingUser? = nil {
        didSet {
            guard let user else { return }
            
            let newBalance = BillingBalance(amount: user.totalBalance, currency: user.currency)
            guard newBalance != balance else { return }
            
            balance = newBalance
            newBalance.save()
        }
    }
    
    /// Stays available while the user is loading or failed to load
    private(set) var balance = BillingBalance.load()
    
    func reset() {
        user = nil
        balance = nil
    }
    
    func fetchUserInfo(onUnauthorized: @MainActor @escaping () async -> Void = {}) async {
        guard let token = accessToken() else { return }
        
        let fetchedUser: BillingUser? = await fetchUserInfoAPI(
            accessToken: token,
            onUnauthorized: onUnauthorized,
            onBillingError: SystemAlert.error
        )
        
        // The session may have changed while loading
        guard token == accessToken() else { return }
        
        user = fetchedUser
    }
}
