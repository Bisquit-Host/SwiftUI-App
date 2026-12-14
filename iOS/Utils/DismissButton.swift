import ScrechKit

struct DismissButton: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        // Do not use SFButton(); the title lets the toolbar overflow menu and VoiceOver name the button
        Button("Close", systemImage: "xmark") {
            dismiss()
        }
        // Toolbars color titled buttons by tint, not foregroundStyle
        .tint(.red)
    }
}
