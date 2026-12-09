import ScrechKit

/// Flips to the back while the security code is being entered
struct StripeCardPreviewView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var store: ValueStore
    
    private let fields: StripeCardFields
    
    init(_ fields: StripeCardFields) {
        self.fields = fields
    }
    
    var body: some View {
        StripeCardFlipView(angle: fields.isCVCFocused ? 180 : 0, fields: fields)
            .aspectRatio(PaymentCardStyle.aspectRatio, contentMode: .fit)
            .frame(maxWidth: 280)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .animation(store.bigAssAnimations && !reduceMotion ? .smooth(duration: 0.5) : nil, value: fields)
            .accessibilityHidden(true)
    }
}
