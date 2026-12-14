import ScrechKit

struct AgentChatUsageRow: View {
    let title: LocalizedStringKey
    let fraction: Double
    
    private var clampedFraction: Double {
        min(max(fraction, 0), 1)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                
                Spacer()
                
                Text("\(clampedFraction, format: .percent.precision(.fractionLength(0))) used")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            
            ProgressView(value: clampedFraction)
                .tint(clampedFraction >= 0.9 ? .red : clampedFraction >= 0.7 ? .orange : .accentColor)
        }
    }
}

#Preview {
    List {
        AgentChatUsageRow(title: "Daily limit", fraction: 0.42)
    }
    .darkSchemePreferred()
}
