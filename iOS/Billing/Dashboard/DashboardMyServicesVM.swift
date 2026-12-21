import Foundation

@Observable
final class DashboardMyServicesVM {
    private let servicesVM = MyServiceListVM()
    private let operationsVM = SheetTopupVM()
    private var hasLoaded = false
    
    var services: [BillingMyService] {
        servicesVM.services
    }
    
    var state: DashboardMyServicesState {
        let services = services
        let operations = operationsVM.operations
        
        guard services.isEmpty else {
            return .loaded(services.map(\.listID))
        }
        
        // Before the first load finishes, empty data doesn't mean the user has no services
        if !hasLoaded || servicesVM.isLoading || (operations.isEmpty && operationsVM.isLoading) {
            return .loading
        }
        
        return operations.isEmpty ? .testAccess : .empty
    }
    
    func reload() async {
        async let services: () = servicesVM.loadMyServices()
        async let operations: () = operationsVM.fetchOperations()
        
        let _ = await (services, operations)
        
        guard !Task.isCancelled else { return }
        hasLoaded = true
    }
}
