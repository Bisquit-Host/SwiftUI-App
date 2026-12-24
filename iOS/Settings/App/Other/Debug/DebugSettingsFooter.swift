import SwiftUI

struct DebugSettingsFooter: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("Designed by \(Brand.name) in Amsterdam")
            
            Text("Compiled in Russia with love ♥️")
        }
        .footnote()
        .secondary()
        .padding(.vertical, 5)
    }
}
