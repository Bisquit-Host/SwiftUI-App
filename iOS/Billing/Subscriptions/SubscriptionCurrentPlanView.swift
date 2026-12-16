import SwiftUI
import BisquitoNet

/// The active plan, with the switch that decides whether it renews or ends
struct SubscriptionCurrentPlanView: View {
    @Environment(SubscriptionsVM.self) private var vm
    
    private let subscription: SubscriptionStatus
    private let productID: String
    
    init(_ subscription: SubscriptionStatus, productID: String) {
        self.subscription = subscription
        self.productID = productID
        _autorenew = State(initialValue: subscription.autorenew)
    }
    
    @State private var autorenew: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Your current plan")
                .semibold()
                .secondary()
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(.secondary.opacity(0.12), in: .capsule)
            
            Toggle(isOn: $autorenew) {
                Text(autorenew ? "Renews \(date)" : "Ends \(date)")
                    .subheadline()
            }
            .toggleStyle(.switch)
            .disabled(vm.submittingProduct != nil)
        }
        .onChange(of: subscription.autorenew) { _, newValue in
            autorenew = newValue
        }
        .onChange(of: autorenew) { _, newValue in
            guard newValue != subscription.autorenew else { return }
            
            Task {
                await vm.setAutorenew(newValue, product: productID)
                autorenew = vm.products?
                    .first { $0.id == productID }?
                    .subscription?.autorenew ?? subscription.autorenew
            }
        }
    }
    
    private var date: String {
        subscription.expiresAt.formatted(date: .abbreviated, time: .omitted)
    }
}
