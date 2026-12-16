import SwiftUI
import BisquitoNet

/// Name, price and benefits of one plan
struct SubscriptionPlanCard: View {
    @Environment(DashboardVM.self) private var dashboardVM
    
    private let tier: SubscriptionTier
    private let product: SubscriptionProduct
    
    init(_ tier: SubscriptionTier, in product: SubscriptionProduct) {
        self.tier = tier
        self.product = product
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(tier.name)
                    .headline()
                
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(formatCurrency(tier.price, user: dashboardVM.user))
                        .title(.semibold)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    
                    Text("/ 30 days")
                        .subheadline()
                        .secondary()
                }
            }
            
            if let subscription = product.subscription, subscription.tier == tier.id {
                SubscriptionCurrentPlanView(subscription, productID: product.id)
            } else {
                SubscribeButton(tier, in: product)
            }
            
            if !tier.benefits.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(tier.benefits, id: \.self) {
                        Label($0, systemImage: "checkmark")
                            .subheadline()
                            .labelIconToTitleSpacing(8)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .dashboardButtonCardBackground()
    }
}
