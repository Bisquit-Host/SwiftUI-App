import ScrechKit

struct AgentChatContextWindowSlider: View {
    @Environment(AgentChatVM.self) private var vm
    @State private var value = 0.0
    
    private static let step = 8_000.0
    
    var body: some View {
        VStack(alignment: .leading) {
            LabeledContent("Context window") {
                Text("\(Int(value / 1000))K")
                    .monospacedDigit()
            }
            
            Slider(
                value: $value,
                in: Double(vm.codexContextWindowDefault)...Double(vm.codexContextWindowMax),
                step: Self.step
            ) { isEditing in
                guard !isEditing else { return }
                
                commit()
            }
            .disabled(vm.preferencesLocked)
            
            Text("A larger context window keeps more history before the agent summarizes, at a higher cost per turn")
                .footnote()
                .foregroundStyle(.secondary)
        }
        .onAppear {
            value = Double(vm.codexContextWindow)
        }
        .onChange(of: vm.codexContextWindow) { _, newValue in
            value = Double(newValue)
        }
    }
    
    private func commit() {
        let newValue = Int(value)
        guard newValue != vm.codexContextWindow else { return }
        
        vm.codexContextWindow = newValue
        
        Task {
            await vm.updatePreferences()
        }
    }
}
