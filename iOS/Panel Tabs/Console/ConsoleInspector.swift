import ScrechKit

struct ConsoleInspector: View {
    @Environment(ConsoleVM.self) private var vm
    @EnvironmentObject private var store: ValueStore
    
    var body: some View {
        @Bindable var vm = vm
        
        List {
            Section {
                Stepper("Font Size: \(Int(vm.fontSize))", value: $vm.fontSize, in: 6...32)
            }
            
            Section {
                Toggle("Messenger style", isOn: $store.consoleMessengerDesign)
            }
            
            CommandHistory()
        }
        .toolbar {
            DismissButton()
        }
        .refreshableTask {
            await vm.fetchCommandHistory()
        }
    }
}

#Preview {
    ConsoleInspector()
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
        .environmentObject(ValueStore())
}
