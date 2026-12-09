import SwiftUI

struct AddPaymentMethodOptionView: View {
    private let option: PaymentMethodOption
    
    init(_ option: PaymentMethodOption) {
        self.option = option
    }
    
    var body: some View {
        switch option {
        case .tbankCard: TBankCardBindingView()
        case .sbp: SBPBindingView()
        case .stripeCard: StripeCardView()
        }
    }
}
