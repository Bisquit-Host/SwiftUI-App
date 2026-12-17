import SwiftUI

struct TopupProviderSheetRow: View {
    let provider: PaymentProvider
    let isSelected: Bool
    let action: () -> Void
    
    private var paymentSystems: [String] {
        switch provider.method?.lowercased() {
        case "card":      [String(localized: "Bank cards")]
        case "stripe":    [String(localized: "Bank cards"), String(localized: "Bank transfers"), "Klarna", "iDeal"]
        case "app_store": [String(localized: "In-app purchases")]
        default:          []
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                TopupProviderIcon(provider)
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(provider.name)
                            .subheadline(.semibold)
                        
                        if !provider.isAppStore {
                            Text(provider.currency.displaySymbol)
                                .footnote()
                                .secondary()
                        }
                    }
                    
                    if !paymentSystems.isEmpty {
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(paymentSystems, id: \.self) {
                                Text($0)
                                    .footnote()
                                    .secondary()
                            }

                            if provider.isAppStore {
                                Text("Processing might take a few hours")
                                    .footnote()
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .padding(12)
            .padding(.trailing, isSelected ? 28 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.primary.opacity(0.04), in: .rect(cornerRadius: 12))
            .overlay(alignment: .trailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .padding(.trailing, 12)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.primary.opacity(0.2) : .primary.opacity(0.05), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
