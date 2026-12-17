import ScrechKit
import BisquitoNet

struct TopupSection: View {
    @Environment(SheetTopupVM.self) private var vm
    
    @Binding var amount: String
    @Binding var selectedProvider: PaymentProvider?
    let currency: BillingCurrency
    let billingUserID: Int
    let minimumTopupAmount: Int64
    let showsPaymentProviderPicker: Bool
    
    private let amountFieldSide = 48.0
    
    private var minusDisabled: Bool {
        (parseCurrencyInput(amount, currency: currency) ?? 0) <= minimumTopupAmount
    }
    
    private var isAppStoreSelected: Bool {
        vm.operations.isEmpty || selectedProvider?.isAppStore == true
    }
    
    var body: some View {
        VStack(spacing: 10) {
            if isAppStoreSelected {
                TopupAppStoreProductView(billingUserID: billingUserID)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.primary.opacity(0.04), in: .rect(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.primary.opacity(0.05), lineWidth: 1)
                    }
            } else {
                HStack(spacing: 10) {
                    TextField("Amount, \(currency.rawValue)", text: $amount)
                        .title3(.semibold, design: .rounded)
                        .limitInputLength($amount, length: 10)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                        .monospacedDigit()
                        .padding(.horizontal, 12)
                        .frame(height: amountFieldSide)
                        .background(.primary.opacity(0.04), in: .rect(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.primary.opacity(0.05), lineWidth: 1)
                        }
                        .overlay {
                            Text(currency.displaySymbol)
                                .title3(.semibold, design: .rounded)
                                .secondary()
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing)
                                .numericTransition()
                        }
                    
                    HStack(spacing: 8) {
                        Button {
                            adjustAmount(-currency.stepAmountMinor)
                        } label: {
                            Image(systemName: "minus")
                                .frame(amountFieldSide)
                                .background(.primary.opacity(0.04), in: .rect(cornerRadius: 12))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.primary.opacity(0.05), lineWidth: 1)
                                }
                                .roundedHoverEffect()
                        }
                        .buttonStyle(.plain)
                        .disabled(minusDisabled)
                        .opacity(minusDisabled ? 0.5 : 1)
                        
                        Button {
                            adjustAmount(currency.stepAmountMinor)
                        } label: {
                            Image(systemName: "plus")
                                .frame(amountFieldSide)
                                .background(.primary.opacity(0.04), in: .rect(cornerRadius: 12))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.primary.opacity(0.05), lineWidth: 1)
                                }
                                .roundedHoverEffect()
                        }
                        .buttonStyle(.plain)
                    }
                    .title3(.semibold)
                    .foregroundStyle(.foreground)
                    .frame(width: amountFieldSide * 2 + 8)
                }
            }
            
            if showsPaymentProviderPicker {
                TopupProviderList($selectedProvider, providers: vm.providers)
            }
            
            if !isAppStoreSelected {
                TopupButton(amount: amount, currency: currency, minimumTopupAmount: minimumTopupAmount, selectedProvider: $selectedProvider)
            }
        }
    }
    
    private func adjustAmount(_ delta: Int64) {
        let current = parseCurrencyInput(amount, currency: currency) ?? 0
        let updated = max(minimumTopupAmount, current + delta)
        
        amount = formatCurrencyInput(updated, currency: currency)
    }
}
