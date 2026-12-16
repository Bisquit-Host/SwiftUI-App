import SwiftUI
import BisquitoNet

/// One product as a grid of plan cards, one per tier
struct SubscriptionProductSection: View {
    private let product: SubscriptionProduct
    
    init(_ product: SubscriptionProduct) {
        self.product = product
    }
    
    private let columns = [
        GridItem(.adaptive(minimum: 280), spacing: 12)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(product.name)
                .title3(.semibold)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(product.plans) {
                    SubscriptionPlanCard($0, in: product)
                }
            }
        }
    }
}
