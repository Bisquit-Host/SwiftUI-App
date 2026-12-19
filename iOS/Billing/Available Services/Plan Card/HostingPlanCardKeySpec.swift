import ScrechKit

struct HostingPlanCardKeySpec: View {
    private let value: String
    private let label: Text

    init(_ value: String, label: Text) {
        self.value = value
        self.label = label
    }

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .title3(.semibold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            label
                .caption()
                .secondary()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}
