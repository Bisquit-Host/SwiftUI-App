import SwiftUI

struct ConsoleMessengerMessage: View {
    @Environment(ConsoleVM.self) private var vm
    
    private let message: AttributedString
    
    init(_ message: AttributedString) {
        self.message = message
    }
    
    @State private var fontDesign: Font.Design = .monospaced
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Text(message)
                .fontDesign(fontDesign)
                .fontSize(vm.fontSize)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: .rect(cornerRadius: 18))
            
            Spacer(minLength: 40)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ConsoleMessengerMessage("Preview output message")
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
}
