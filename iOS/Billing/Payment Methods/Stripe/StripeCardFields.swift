/// What the Stripe page reports about its fields. Card digits never leave the page
struct StripeCardFields: Decodable, Equatable {
    var version = 0
    var brand = "unknown"
    var isNumberComplete = false
    var isExpiryComplete = false
    var isCVCComplete = false
    var isCVCFocused = false
    var error: String?
    
    var isComplete: Bool {
        isNumberComplete && isExpiryComplete && isCVCComplete
    }
}
