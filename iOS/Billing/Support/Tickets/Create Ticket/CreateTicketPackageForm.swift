import ScrechKit
import BisquitoNet

/// Template that opens a ticket from a game plan and game selection, e.g. a test period
struct CreateTicketPackageForm: View {
    @Environment(TicketListVM.self) private var vm
    
    @State private var plansVM = HostingPlanListVM()
    @State private var planID: Int?
    @State private var nestID: Int?
    @State private var nests: [BillingHostingNest] = []
    
    private let topic: SupportTopicDTO
    
    init(_ topic: SupportTopicDTO) {
        self.topic = topic
    }
    
    private var plans: [BillingHostingPlan] {
        plansVM.gamePlans.filter {
            plansVM.isAvailable($0, in: .game)
        }
    }
    
    private var plan: BillingHostingPlan? {
        plans.first { $0.id == planID }
    }
    
    private var nest: BillingHostingNest? {
        nests.first { $0.id == nestID }
    }
    
    var body: some View {
        Form {
            if !topic.content.isEmpty {
                CreateTicketTopicContentSection(topic.content)
            }
            
            Section {
                Picker(topic.inputLabel ?? String(localized: "Package"), selection: $planID) {
                    Text("Select a package")
                        .tag(Int?.none)
                    
                    ForEach(plans) {
                        Text(planLabel($0))
                            .tag(Int?.some($0.id))
                    }
                }
                .disabled(plansVM.isLoading)
                
                if plan != nil && !nests.isEmpty {
                    Picker("Game", selection: $nestID) {
                        Text("-")
                            .tag(Int?.none)
                        
                        ForEach(nests) {
                            Text($0.name)
                                .tag(Int?.some($0.id))
                        }
                    }
                }
            }
        }
        .navigationTitle(topic.title)
        .task {
            await plansVM.load(.game)
        }
        .task(id: planID) {
            await loadNests()
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    vm.showCreateSheet = false
                }
                .tint(.red)
            }
            
            ToolbarItem(placement: .confirmationAction) {
                AsyncButton(action: createTicket) {
                    Label("Create", systemImage: "checkmark")
                }
                .disabled(plan == nil || nest == nil)
            }
        }
    }
    
    private func planLabel(_ plan: BillingHostingPlan) -> String {
        guard let location = plansVM.location(for: plan, in: .game) else {
            return plan.name
        }
        
        return "\(plan.name) — \(location.name)"
    }
    
    private func loadNests() async {
        nestID = nil
        nests = []
        
        guard let planID else { return }
        
        let options = await plansVM.loadOrderOptions(for: .game, planID: planID)
        
        guard planID == self.planID else { return }
        
        nests = options.nests
    }
    
    private func createTicket() async {
        guard let plan, let nest else { return }
        
        let location = plansVM.location(for: plan, in: .game)?.name ?? "-"
        let packageLine = String(localized: "Selected package: \(plan.name) (\(location))")
        let gameLine = String(localized: "Game: \(nest.name)")
        
        if let _ = await vm.createTicket(
            "\(topic.title): \(plan.name)",
            message: "\(packageLine)\n\(gameLine)",
            attachments: []
        ) {
            vm.showCreateSheet = false
            await vm.fetchTickets()
        }
    }
}
