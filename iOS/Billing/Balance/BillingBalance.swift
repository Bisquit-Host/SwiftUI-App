import BisquitoNet
import Foundation
import OSLog

/// Balance shown in the toolbar, cached until the billing session token changes
nonisolated struct BillingBalance: Codable, Equatable, Sendable {
    let amount: Int64
    let currency: BillingCurrency
    
    private enum CodingKeys: String, CodingKey {
        case amount, currency
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(amount, forKey: .amount)
        try container.encode(currency.rawValue, forKey: .currency)
    }
    
    static func load(from defaults: UserDefaults = .standard) -> Self? {
        guard let data = defaults.data(forKey: billingBalanceCacheKey) else { return nil }
        
        do {
            return try JSONDecoder().decode(Self.self, from: data)
        } catch {
            Logger().error("Failed to load cached balance: \(error)")
            defaults.removeObject(forKey: billingBalanceCacheKey)
            return nil
        }
    }
    
    func save(to defaults: UserDefaults = .standard) {
        do {
            defaults.set(try JSONEncoder().encode(self), forKey: billingBalanceCacheKey)
        } catch {
            Logger().error("Failed to cache balance: \(error)")
        }
    }
}
