import SwiftUI

struct ServiceChangePlanLoader<VM: ServiceDetailsVM & ServiceDetailsVMProtocol>: View {
    @State private var vm = VM()
    
    private let serviceId: Int
    
    init(_ serviceId: Int) {
        self.serviceId = serviceId
    }
    
    var body: some View {
        Group {
            if vm.service == nil {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ServiceUpgradeSection<VM>()
            }
        }
        .environment(vm)
        .task {
            await vm.load(serviceId)
        }
    }
}
