import ScrechKit

struct StripeCardBackView: View {
    private let fields: StripeCardFields
    
    init(_ fields: StripeCardFields) {
        self.fields = fields
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Rectangle()
                .fill(.black.opacity(0.7))
                .frame(height: 36)
            
            Text(verbatim: "•••")
                .headline()
                .foregroundStyle(.black.opacity(fields.isCVCComplete ? 1 : 0.4))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(8)
                .background(.white, in: .rect(cornerRadius: 8))
                .padding(.horizontal, 20)
            
            Spacer()
        }
        .padding(.top, 20)
        .background {
            PaymentCardBackgroundView(style: PaymentCardStyle(brand: fields.brand))
        }
    }
}
