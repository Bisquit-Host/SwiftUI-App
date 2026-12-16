import ScrechKit

struct ConsoleCommandTextField: View {
    @Environment(ConsoleVM.self) private var vm
    
    var isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    
    var body: some View {
        @Bindable var vm = vm
        
        TextField("Type a command", text: $vm.command)
            .monospaced()
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .focused(isFocused)
            .onSubmit(onSubmit)
    }
}

#Preview {
    @Previewable @FocusState var isFocused: Bool
    
    ConsoleCommandTextField(isFocused: $isFocused, onSubmit: {})
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
}
