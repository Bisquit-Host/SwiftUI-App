import ScrechKit
import BisquitoNet

struct PaymentMethodsView: View {
    @Environment(PaymentMethodsVM.self) private var vm
    @Environment(DashboardVM.self) private var dashboardVM
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var store: ValueStore
    
    @State private var sheetAdd = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if vm.methods.isEmpty {
                    PaymentMethodsEmptyView()
                } else {
                    BillingSectionCard {
                        ForEach(vm.methods) { method in
                            PaymentMethodRowView(method)
                            
                            if method.id != vm.methods.last?.id {
                                Divider()
                                    .padding(.leading, 44)
                            }
                        }
                    }
                    .frame(maxWidth: 420)
                    .animation(store.bigAssAnimations && !reduceMotion ? .bouncy : nil, value: vm.methods)
                    
                    Text("Auto-renewal uses your balance first, then the default payment method")
                        .footnote()
                        .secondary()
                        .multilineTextAlignment(.center)
                }
                
                if vm.methods.count >= PaymentMethodsVM.limit {
                    Text("You can save up to \(PaymentMethodsVM.limit) payment methods")
                        .footnote()
                        .secondary()
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Payment methods")
        .navigationBarTitleDisplayMode(.inline)
        .scrollIndicators(.hidden)
        .refreshableTask {
            await refresh()
        }
        .safeAreaInset(edge: .bottom) {
            if vm.canAdd {
                Button {
                    sheetAdd = true
                } label: {
                    Label("Add payment method", systemImage: "plus")
                        .semibold()
                        .frame(maxWidth: .infinity)
                }
#if !os(visionOS)
                .buttonStyle(.glassProminent)
#endif
                .controlSize(.large)
                .frame(maxWidth: 420)
                .padding()
            }
        }
        .sheet(isPresented: $sheetAdd, onDismiss: refreshAfterAdding) {
            AddPaymentMethodTray(options: vm.options)
        }
    }
    
    private func refresh() async {
        await vm.fetchIfAvailable(currency: dashboardVM.user?.currency)
    }
    
    // Also covers methods the bank confirmed after the tray was closed
    private func refreshAfterAdding() {
        Task {
            await refresh()
        }
    }
}
