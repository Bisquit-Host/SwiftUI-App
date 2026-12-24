import Foundation
import BisquitoNet

extension BillingCurrency {
    /// Currencies the brand sells in
    nonisolated static let brandCases = allCases.filter {
        Brand.currencyCodes.contains($0.rawValue)
    }
    
    /// Used when there is no account to take the currency from
    nonisolated static let brandDefault = Brand.currencyCodes.lazy.compactMap(Self.init).first ?? .EUR
    
    /// Preselected at sign-up
    nonisolated static var signupDefault: Self {
        let preferred: Self = Locale.current.identifier.localizedCaseInsensitiveContains("ru") ? .RUB : .EUR
        return brandCases.contains(preferred) ? preferred : brandDefault
    }
}
