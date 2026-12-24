import SwiftUI

struct AppSettings: View {
    var body: some View {
        ScrollView {
#if !os(visionOS)
            if Icon.available.count > 1 {
                AppIconSettings()
            }
#endif
            CacheSettings()
            OtherAppSettings()
        }
        .scrollIndicators(.never)
        .scenePadding(.horizontal)
    }
}

#Preview {
    AppSettings()
        .darkSchemePreferred()
        .environmentObject(ValueStore())
}
