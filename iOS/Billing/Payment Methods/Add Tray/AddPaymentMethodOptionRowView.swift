import ScrechKit

struct AddPaymentMethodOptionRowView: View {
    @Environment(AddPaymentMethodVM.self) private var vm
    
    private let option: PaymentMethodOption
    
    init(_ option: PaymentMethodOption) {
        self.option = option
    }
    
    var body: some View {
        let isSelected = vm.selectedOption == option
        
        Button {
            vm.selectedOption = option
        } label: {
            HStack(spacing: 14) {
                Group {
                    switch option {
                    case .sbp:
                        SBPLogoView(size: 26)
                        
                    case .stripeCard:
                        logo(.stripe)
                        
                    case .tbankCard:
                        logo(.tbank)
                    }
                }
                .frame(width: 36, height: 28)
                
                Text(option.title)
                    .semibold()
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .title3()
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                    .contentTransition(.symbolEffect)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .background(.fill.quaternary, in: .rect(cornerRadius: 18))
            .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    private func logo(_ image: ImageResource) -> some View {
        Image(image)
            .resizable()
            .frame(width: 26, height: 26)
            .clipShape(.rect(cornerRadius: 6.5))
            .accessibilityHidden(true)
    }
}
