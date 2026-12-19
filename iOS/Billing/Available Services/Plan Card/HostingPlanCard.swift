import ScrechKit

struct HostingPlanCard: View {
    @Environment(HostingPlanListVM.self) private var vm

    private let plan: BillingHostingPlan
    private let category: BillingHostingCategory
    private let onPurchase: (() -> Void)?

    init(_ plan: BillingHostingPlan, in category: BillingHostingCategory, onPurchase: (() -> Void)? = {}) {
        self.plan = plan
        self.category = category
        self.onPurchase = onPurchase
    }

    var body: some View {
        let isAvailable = vm.isAvailable(plan, in: category)

        VStack(alignment: .leading, spacing: 16) {
            HostingPlanCardHeader(plan, isAvailable: isAvailable)

            VStack(spacing: 12) {
                HostingPlanCardKeySpecs(plan)

                HostingPlanCardSpecList(plan)
            }
            .opacity(isAvailable ? 1 : 0.5)

            Spacer(minLength: 0)

            HostingPlanCardPrice(plan, in: category, onPurchase: onPurchase)
        }
        .padding(20)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.background.secondary, in: .rect(cornerRadius: 24))
    }
}

#Preview {
    HostingPlanCard(.preview, in: .game)
        .padding()
        .darkSchemePreferred()
        .environment(HostingPlanListVM())
}
