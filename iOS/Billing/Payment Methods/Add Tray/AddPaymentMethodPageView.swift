import SwiftUI

/// A scrollable tray page that reports its height so the sheet can fit it
struct AddPaymentMethodPageView<Content: View>: View {
    @Environment(AddPaymentMethodVM.self) private var vm
    
    private let id: String
    private let title: LocalizedStringResource
    private let content: Content
    
    init(_ title: LocalizedStringResource, id: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.id = id
        self.content = content()
    }
    
    var body: some View {
        ScrollView {
            content
                .padding([.horizontal, .bottom], 24)
                .padding(.top, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onScrollGeometryChange(for: Double.self) {
            $0.contentSize.height + $0.contentInsets.top + $0.contentInsets.bottom
        } action: { _, height in
            vm.pageHeights[id] = height
        }
        .navigationTitle(Text(title))
        .navigationBarTitleDisplayMode(.inline)
    }
}
