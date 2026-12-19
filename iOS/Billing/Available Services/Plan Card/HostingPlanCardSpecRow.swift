import ScrechKit

struct HostingPlanCardSpecRow: View {
    private let title: LocalizedStringKey
    private let value: String

    init(_ title: LocalizedStringKey, value: String) {
        self.title = title
        self.value = value
    }

    var body: some View {
        HStack {
            Text(title)
                .secondary()

            Spacer()

            Text(value)
                .monospacedDigit()
        }
        .subheadline()
        .accessibilityElement(children: .combine)
    }
}
