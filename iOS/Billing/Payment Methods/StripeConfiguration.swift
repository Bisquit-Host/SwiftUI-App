/// The card form stays hidden while the key is empty
enum StripeConfiguration {
    /// Publishable key (pk_live_...) of the billing Stripe account, safe to ship in the app
    static let publishableKey = Brand.stripePublishableKey
    
    /// Stripe Elements run on this origin
    static let origin = Brand.billingURL
    
    static var isConfigured: Bool {
        !publishableKey.isEmpty
    }
}
