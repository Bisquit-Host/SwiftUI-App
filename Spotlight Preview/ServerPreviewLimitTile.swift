import ScrechKit

struct ServerPreviewLimitTile: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let value: String?
    
    /// - Parameter value: `nil` means the limit is unlimited
    init(_ title: LocalizedStringKey, systemImage: String, value: String?) {
        self.title = title
        self.systemImage = systemImage
        self.value = value
    }
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .title2()
                .foregroundStyle(.tint)
            
            Text(value ?? "∞")
                .headline()
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(title)
                .caption()
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .background(.fill.tertiary, in: .rect(cornerRadius: 16))
    }
}
