import Foundation
import OSLog

/// Last loaded services, removed whenever the billing session token changes
nonisolated struct BillingServicesCache: Codable, Equatable, Sendable {
    let cloud: [CloudServiceSummary]
    let game: [BillingGameServiceSummary]
    let bot: [BillingBotServiceSummary]
    
    static func load(from defaults: UserDefaults = .standard) -> Self? {
        guard let data = defaults.data(forKey: billingServicesCacheKey) else { return nil }
        
        do {
            return try JSONDecoder().decode(Self.self, from: data)
        } catch {
            Logger().error("Failed to load cached services: \(error)")
            defaults.removeObject(forKey: billingServicesCacheKey)
            return nil
        }
    }
    
    func save(to defaults: UserDefaults = .standard) {
        do {
            defaults.set(try JSONEncoder().encode(self), forKey: billingServicesCacheKey)
        } catch {
            Logger().error("Failed to cache services: \(error)")
        }
    }
}
