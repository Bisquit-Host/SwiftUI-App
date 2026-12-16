import SwiftUI

struct SubscriptionsErrorView: View {
    @Environment(SubscriptionsVM.self) private var vm
    
    private let message: String
    
    init(_ message: String) {
        self.message = message
    }
    
    var body: some View {
        ContentUnavailableView {
            Label("Failed to load subscriptions", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") {
                Task {
                    await vm.fetch()
                }
            }
            .disabled(vm.isLoading)
        }
    }
}
