import SwiftUI
import BisquitoNet

/// Confirms a 30-day charge from the balance. Short on balance, offers a top-up instead
struct SubscribeButton: View {
    @Environment(SubscriptionsVM.self) private var vm
    @Environment(DashboardVM.self) private var dashboardVM
    @Environment(ConfettiVM.self) private var confetti
    @Environment(BiometryVM.self) private var biometry
    @EnvironmentObject private var store: ValueStore
    
    private let tier: SubscriptionTier
    private let product: SubscriptionProduct
    
    init(_ tier: SubscriptionTier, in product: SubscriptionProduct) {
        self.tier = tier
        self.product = product
    }
    
    @State private var alertConfirm = false
    @State private var alertTopup = false
    
    var body: some View {
        Button {
            if hasEnoughBalance {
                alertConfirm = true
            } else {
                alertTopup = true
            }
        } label: {
            if vm.submittingProduct == product.id {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else {
                Text("Get \(tier.name)")
                    .semibold()
                    .frame(maxWidth: .infinity)
            }
        }
#if !os(visionOS)
        .buttonStyle(.glassProminent)
#endif
        .controlSize(.large)
        // The backend cannot change the tier of an active subscription
        .disabled(product.subscription != nil || vm.submittingProduct != nil)
        .alert("\(product.name) \(tier.name)", isPresented: $alertConfirm) {
            Button("Pay \(formatCurrency(tier.price, user: dashboardVM.user))", role: .confirm, action: subscribe)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("30 days, charged from balance")
        }
        .alert("Insufficient funds", isPresented: $alertTopup) {
            Button("Cancel", role: .cancel) {}

            Button("Top up") {
                vm.sheetTopup = true
            }
        } message: {
            Text("Top up \(formatCurrency(shortfall, user: dashboardVM.user)) to subscribe")
        }
    }
    
    /// Bonus balance cannot pay for subscriptions
    private var shortfall: Int64 {
        max(tier.price - (dashboardVM.user?.balance ?? 0), 0)
    }
    
    private var hasEnoughBalance: Bool {
        dashboardVM.user != nil && shortfall == 0
    }
    
    private func subscribe() {
        Task {
            if store.useBiometry, await !biometry.authenticate() {
                SystemAlert.error("Biometry authentication failed")
                return
            }
            
            guard await vm.subscribe(product: product.id, tier: tier.id) else { return }
            
            SystemAlert.done("Subscription active")
            confetti.launchConfetti()
            await dashboardVM.fetchUserInfo()
        }
    }
}
