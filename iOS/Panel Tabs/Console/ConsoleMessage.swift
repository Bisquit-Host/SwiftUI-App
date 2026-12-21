import SwiftUI

struct ConsoleMessage: View {
    @Environment(ConsoleVM.self) private var vm
    
    private let message: AttributedString
    
    init(_ message: AttributedString) {
        self.message = message
    }
    
    @State private var fontDesign: Font.Design = .monospaced
    
    var body: some View {
        Text(message)
            .fontDesign(fontDesign)
            .fontSize(vm.fontSize)
            .multilineTextAlignment(.leading)
    }
}

#Preview {
    ConsoleMessage("Preview")
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
}
