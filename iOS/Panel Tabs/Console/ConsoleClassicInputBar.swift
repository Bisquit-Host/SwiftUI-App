import ScrechKit

struct ConsoleClassicInputBar: View {
    @Environment(ConsoleVM.self) private var vm
    
    var isFocused: FocusState<Bool>.Binding
    let sendCommand: () -> Void
    
    var body: some View {
        @Bindable var vm = vm
        
        GlassEffectContainer {
            HStack {
                PowerSwitch()
                    .frame(45)
                    .glassEffect(in: .circle)
                
                HStack {
                    ConsoleCommandTextField(isFocused: isFocused, onSubmit: sendCommand)
                    
                    if !vm.command.isEmpty {
                        Button("Clear", systemImage: "delete.left") {
                            vm.command = ""
                        }
                        .secondary()
                        .labelStyle(.iconOnly)
                    }
                }
                .padding(.horizontal)
                .frame(minHeight: 45)
                .glassEffect(in: .capsule)
            }
        }
        .animation(.default, value: vm.command)
        .padding()
    }
}

#Preview {
    @Previewable @FocusState var isFocused: Bool
    
    ConsoleClassicInputBar(isFocused: $isFocused, sendCommand: {})
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
}
