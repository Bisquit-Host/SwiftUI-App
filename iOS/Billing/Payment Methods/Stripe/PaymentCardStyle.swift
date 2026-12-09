import SwiftUI

/// Colors for the card preview while a card is being entered
struct PaymentCardStyle {
    nonisolated static let aspectRatio = 1.586
    
    let colors: [Color]
    
    init(brand: String?) {
        switch brand?.lowercased() {
        case "visa":
            colors = [Color(red: 0.1, green: 0.2, blue: 0.56), Color(red: 0.12, green: 0.4, blue: 0.82)]
            
        case "mastercard":
            colors = [Color(red: 0.16, green: 0.15, blue: 0.18), Color(red: 0.52, green: 0.2, blue: 0.12)]
            
        case "amex":
            colors = [Color(red: 0, green: 0.36, blue: 0.5), Color(red: 0.06, green: 0.46, blue: 0.56)]
            
        default:
            colors = [Color(red: 0.2, green: 0.21, blue: 0.28), Color(red: 0.34, green: 0.35, blue: 0.46)]
        }
    }
}
