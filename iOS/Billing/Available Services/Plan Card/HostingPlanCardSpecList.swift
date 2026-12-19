import ScrechKit

struct HostingPlanCardSpecList: View {
    private let plan: BillingHostingPlan

    init(_ plan: BillingHostingPlan) {
        self.plan = plan
    }

    var body: some View {
        VStack(spacing: 8) {
            if let network = plan.networkDescription {
                HostingPlanCardSpecRow("Network", value: network)
            }

            if let databases = plan.databases {
                HostingPlanCardSpecRow("Databases", value: count(databases))
            }

            if let backups = plan.backups {
                HostingPlanCardSpecRow("Backups", value: count(backups))
            }

            if let allocations = plan.allocations {
                HostingPlanCardSpecRow("Ports", value: count(allocations))
            }
        }
        .padding(.horizontal, 4)
    }

    private func count(_ value: Int) -> String {
        value > 0 ? value.formatted() : "—"
    }
}
