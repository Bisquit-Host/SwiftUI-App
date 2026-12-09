import ScrechKit
import BisquitoNet

struct StripeCardFrontView: View {
    private let fields: StripeCardFields
    
    init(_ fields: StripeCardFields) {
        self.fields = fields
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image(systemName: "creditcard.fill")
                
                Spacer()
                
                if fields.brand != "unknown" {
                    Text(PaymentMethod.brandName(fields.brand))
                        .transition(.blurReplace)
                }
            }
            .headline()
            
            Spacer()
            
            Text(verbatim: "•••• •••• •••• ••••")
                .title3(.semibold)
                .opacity(fields.isNumberComplete ? 1 : 0.4)
            
            Spacer()
            
            Text(verbatim: "••/••")
                .subheadline(.semibold)
                .opacity(fields.isExpiryComplete ? 1 : 0.4)
        }
        .lineLimit(1)
        .padding(20)
        .foregroundStyle(.white)
        .background {
            PaymentCardBackgroundView(style: PaymentCardStyle(brand: fields.brand))
        }
    }
}
