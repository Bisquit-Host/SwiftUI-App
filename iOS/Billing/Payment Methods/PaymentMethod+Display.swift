import SwiftUI
import BisquitoNet

extension PaymentMethod {
    var isSBP: Bool {
        brand?.uppercased() == "SBP"
    }
    
    var isTBank: Bool {
        gatewayId.lowercased() == "tbank"
    }
    
    var title: String {
        if isSBP {
            return String(localized: "SBP")
        }
        
        guard let brand, !brand.isEmpty else {
            return String(localized: isTBank ? "Bank card" : "Card")
        }
        
        return Self.brandName(brand)
    }
    
    /// Bank name for SBP, masked digits for cards
    var detail: String? {
        if let last4, !last4.isEmpty {
            return "****\(last4)"
        }
        
        guard let label else { return nil }
        
        if isSBP {
            let bank = label.replacing(/^(СБП|SBP)\s*/, with: "")
            return bank.isEmpty ? nil : bank
        }
        
        return label.replacing(/^[*•\s]+/, with: "****")
    }
    
    var expiration: String? {
        guard let expMonth, let expYear else { return nil }
        
        let month = expMonth.formatted(.number.precision(.integerLength(2)).grouping(.never))
        let year = (expYear % 100).formatted(.number.precision(.integerLength(2)).grouping(.never))
        return "\(month)/\(year)"
    }
    
    /// Cards work until the end of the month
    var isExpired: Bool {
        guard let expMonth, let expYear else { return false }
        
        let now = Calendar(identifier: .gregorian).dateComponents([.year, .month], from: .now)
        guard let year = now.year, let month = now.month else { return false }
        
        return (expYear, expMonth) < (year, month)
    }
    
    static func brandName(_ brand: String) -> String {
        switch brand.lowercased() {
        case "amex": "American Express"
        case "jcb": "JCB"
        case "mir": "Mir"
        case "unionpay": "UnionPay"
        case "diners": "Diners Club"
        default: brand.capitalized
        }
    }
}
