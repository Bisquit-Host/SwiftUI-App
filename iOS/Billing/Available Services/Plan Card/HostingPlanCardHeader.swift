import ScrechKit

struct HostingPlanCardHeader: View {
    private let plan: BillingHostingPlan
    private let isAvailable: Bool

    init(_ plan: BillingHostingPlan, isAvailable: Bool) {
        self.plan = plan
        self.isAvailable = isAvailable
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.name)
                    .title3(.bold)
                    .foregroundStyle(isAvailable ? .primary : .secondary)
                    .lineLimit(2)

                if let cpuName = plan.cpuName, !cpuName.isEmpty {
                    Text(cpuName)
                        .subheadline()
                        .secondary()
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            if !isAvailable {
                HostingPlanCardSoldOutBadge()
            }
        }
    }
}
