import OSLog
import BisquitoNet

@Observable
final class PaymentMethodsVM {
    /// The backend refuses to save more
    static let limit = 6
    
    private(set) var methods: [PaymentMethod] = []
    private(set) var options: [PaymentMethodOption] = []
    private(set) var isLoading = false
    private(set) var loadFailed = false
    private(set) var pendingMethodID: Int?
    
    /// Users without operations only see in-app purchases
    private(set) var isAvailable = false
    
    /// Charged by auto-renewal when the balance is not enough
    var defaultMethod: PaymentMethod? {
        methods.first(where: \.isDefault) ?? methods.first
    }
    
    var canAdd: Bool {
        !options.isEmpty && methods.count < Self.limit
    }
    
    func fetchIfAvailable(currency: BillingCurrency?) async {
        guard let accessToken = accessToken() else {
            isAvailable = false
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        guard let operations = await fetchOperationsAPI(accessToken: accessToken, take: 1) else {
            guard !Task.isCancelled else { return }
            loadFailed = true
            return
        }
        
        isAvailable = !operations.isEmpty
        guard isAvailable else { return }
        
        await fetch(currency: currency)
    }
    
    func fetch(currency: BillingCurrency?) async {
        guard let accessToken = accessToken() else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        async let gatewaysRequest = fetchPaymentProvidersAPI(accessToken: accessToken)
        
        do {
            methods = try await PaymentMethodsAPI(accessToken: accessToken).list()
            
            guard let gateways = await gatewaysRequest else {
                guard !Task.isCancelled else { return }
                loadFailed = options.isEmpty
                return
            }
            
            options = PaymentMethodOption.available(for: gateways, currency: currency)
            loadFailed = false
        } catch {
            guard !SystemAlert.isCancellation(error), !Task.isCancelled else { return }
            
            loadFailed = true
            Logger().error("Failed to fetch payment methods: \(error.localizedDescription)")
        }
    }
    
    func setDefault(_ method: PaymentMethod, currency: BillingCurrency?) async -> Bool {
        await perform(on: method, currency: currency, failure: "Failed to update the default payment method") {
            try await $0.setDefault(method.id)
        }
    }
    
    func delete(_ method: PaymentMethod, currency: BillingCurrency?) async -> Bool {
        await perform(on: method, currency: currency, failure: "Failed to delete the payment method") {
            try await $0.delete(method.id)
        }
    }
    
    private func perform(
        on method: PaymentMethod,
        currency: BillingCurrency?,
        failure: String,
        _ action: (PaymentMethodsAPI) async throws -> Void
    ) async -> Bool {
        guard pendingMethodID == nil, let accessToken = accessToken() else { return false }
        
        pendingMethodID = method.id
        defer { pendingMethodID = nil }
        
        do {
            try await action(PaymentMethodsAPI(accessToken: accessToken))
        } catch {
            guard !SystemAlert.isCancellation(error) else { return false }
            SystemAlert.error(failure, subtitle: (error as? BillingAPIError)?.billingError?.detail)
            return false
        }
        
        await fetch(currency: currency)
        return true
    }
}
