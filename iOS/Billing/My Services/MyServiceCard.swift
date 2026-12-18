import ScrechKit

struct MyServiceCard: View {
    @State private var cardVM = MyServiceCardVM()
    @Environment(DashboardVM.self) private var vm
    @Environment(NavState.self) private var nav
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    
    private let service: BillingMyService
    
    init(_ service: BillingMyService) {
        self.service = service
    }
    
    @State private var alertRename = false
    @State private var sheetChangePlan = false
    
    var body: some View {
        NavigationLink {
            BillingMyServiceDestinationView(service: service)
                .environment(vm)
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    if differentiateWithoutColor {
                        Text(service.state.title.lowercased().capitalized)
                    }
                    
                    HStack {
                        if !differentiateWithoutColor {
                            PulseCircle(service.state.color)
                        }
                        
                        Text(service.name)
                            .subheadline(.semibold)
                    }
                    
                    HStack(spacing: 6) {
                        MyServiceFlagImage(service.flagUrl)
                        
                        Text(service.location)
                            .footnote()
                            .secondary()
                        
                        if let system = service.system {
                            Text("• \(system)")
                                .footnote()
                                .secondary()
                        }
                    }
                    
                    if let ip = service.ip {
                        Label(ip, systemImage: "network")
                            .footnote()
                            .secondary()
                    }
                }
                
                Spacer()
            }
            .padding(.vertical, 6)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .dashboardButtonCardBackground()
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("serviceCard")
        .contextMenu {
            if service.isPanelService {
                Button("Open in the panel", systemImage: "externaldrive") {
                    Task {
                        await openInPanel()
                    }
                }
                .disabled(cardVM.isOpeningPanel)
            }
            
            Button("Rename", systemImage: "pencil") {
                cardVM.prepareRename(for: service)
                alertRename = true
            }
            .disabled(cardVM.isRenaming)
            
            Button("Change plan", systemImage: "arrow.up.circle") {
                sheetChangePlan = true
            }
            .disabled(service.state == .suspended || service.state == .deleted)
        }
        .sheet($sheetChangePlan) {
            ServiceChangePlanSheet(service)
                .environment(vm)
        }
        .alert("Rename service", isPresented: $alertRename) {
            TextField("New name", text: $cardVM.newName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            
            AsyncButton("Save", role: .confirm) {
                await cardVM.rename(service: service)
            }
            .disabled(cardVM.isRenaming)
            
            Button("Cancel", role: .cancel) {}
        }
    }
    
    private func openInPanel() async {
        guard let serverID = await cardVM.panelServerID(for: service) else { return }
        
        nav.navigate(.toPanel(serverID))
    }
}
