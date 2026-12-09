/// The card form stays hidden while the key is empty
enum StripeConfiguration {
    /// Publishable key (pk_live_...) of the billing Stripe account, safe to ship in the app
    static let publishableKey = "pk_live_51QMyCyJfwVEOO7D1dYDTkyNLC4Gh7IlQLzeIdTMBeg5WNWin4XRGvuvjs6WflxhhdPJB45srHYSvLUg6AhY9aMbv00zbcJ7rA0"
    
    /// Stripe Elements run on this origin
    static let origin = "https://my.bisquit.host"
    
    static var isConfigured: Bool {
        !publishableKey.isEmpty
    }
}
