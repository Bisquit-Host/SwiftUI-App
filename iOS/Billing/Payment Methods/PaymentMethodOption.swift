import SwiftUI
import BisquitoNet

/// A way to add a new saved payment method
enum PaymentMethodOption: String, Identifiable {
    case tbankCard, sbp, stripeCard
    
    var id: String {
        rawValue
    }
    
    var title: LocalizedStringResource {
        switch self {
        case .tbankCard: "Russian bank card"
        case .sbp: "SBP"
        case .stripeCard: "International card"
        }
    }
    
    /// Options of the gateways that charge the user's own currency come first
    static func available(for gateways: [PaymentGatewayInfo], currency: BillingCurrency?) -> [PaymentMethodOption] {
        let sorted = gateways.filter { matches($0, currency) } + gateways.filter { !matches($0, currency) }
        
        return sorted.flatMap { gateway -> [PaymentMethodOption] in
            switch gateway.id.lowercased() {
            case "tbank": [.tbankCard, .sbp]
            case "stripe": StripeConfiguration.isConfigured ? [.stripeCard] : []
            default: []
            }
        }
    }
    
    private static func matches(_ gateway: PaymentGatewayInfo, _ currency: BillingCurrency?) -> Bool {
        guard let currency else { return false }
        return gateway.chargeCurrencies.contains(currency.rawValue)
    }
}
