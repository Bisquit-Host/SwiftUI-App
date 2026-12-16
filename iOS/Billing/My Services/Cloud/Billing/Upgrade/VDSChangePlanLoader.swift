import SwiftUI

struct VDSChangePlanLoader: View {
    @State private var vm = VDSServiceDetailsVM()
    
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
                VDSUpgradeSection(serviceId)
            }
        }
        .environment(vm)
        .task {
            async let details: Void = vm.fetchDetails(serviceId)
            async let packages: Void = vm.fetchChangeablePackages(serviceId)
            _ = await (details, packages)
        }
    }
}
