import SwiftUI

struct ServiceChangePlanSheet: View {
    private let service: BillingMyService
    
    init(_ service: BillingMyService) {
        self.service = service
    }
    
    var body: some View {
        NavigationStack {
            switch service {
            case .cloud(let service):
                VDSChangePlanLoader(service.id)
                
            case .game(let service):
                ServiceChangePlanLoader<GameServiceDetailsVM>(service.id)
                
            case .bot(let service):
                ServiceChangePlanLoader<BotServiceDetailsVM>(service.id)
            }
        }
    }
}
