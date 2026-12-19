import ScrechKit

struct HostingPlanCardKeySpecs: View {
    private let plan: BillingHostingPlan

    init(_ plan: BillingHostingPlan) {
        self.plan = plan
    }

    var body: some View {
        let ram = formatMegaBytes(plan.memory, countStyle: .binary)
        let disk = formatMegaBytes(plan.disk, countStyle: .binary)

        HStack(spacing: 0) {
            HostingPlanCardKeySpec(plan.cpu.clean, label: Text(verbatim: "vCPU"))

            Divider()

            HostingPlanCardKeySpec(ram, label: label("RAM", type: plan.memoryType))

            Divider()

            HostingPlanCardKeySpec(disk, label: label("Disk", type: plan.diskType))
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .background(.fill.quaternary, in: .rect(cornerRadius: 16))
    }

    private func label(_ title: LocalizedStringKey, type: String?) -> Text {
        guard let type, !type.isEmpty else {
            return Text(title)
        }

        return Text(verbatim: type)
    }
}
