import ScrechKit

struct AddPaymentMethodPrimaryButton: View {
    private let title: LocalizedStringKey
    private let isLoading: Bool
    private let action: @MainActor () async -> Void
    
    init(_ title: LocalizedStringKey, isLoading: Bool = false, action: @escaping @MainActor () async -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }
    
    var body: some View {
        AsyncButton(action: action) {
            Text(title)
                .semibold()
                .opacity(isLoading ? 0 : 1)
                .overlay {
                    if isLoading {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .disabled(isLoading)
    }
}
