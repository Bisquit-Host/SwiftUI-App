import SwiftUI

struct ServiceManagementSection<VM: ServiceDetailsVM>: View {
    @Environment(VM.self) private var vm
    @Environment(NavState.self) private var nav
    
    private let serviceId: Int
    
    init(_ serviceId: Int) {
        self.serviceId = serviceId
    }
    
    @State private var isOpening = false
    
    var body: some View {
        ServiceSectionCard("Management") {
            Button {
                Task {
                    await openInPanel()
                }
            } label: {
                if isOpening {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Label("Open in the panel", systemImage: "externaldrive")
                        .semibold()
                        .frame(maxWidth: .infinity)
                }
            }
#if !os(visionOS)
            .buttonStyle(.glass)
#endif
            .disabled(isOpening)
        }
    }
    
    private func openInPanel() async {
        guard !isOpening else { return }
        
        isOpening = true
        defer { isOpening = false }
        
        guard let serverID = await vm.panelServerID(serviceId) else { return }
        
        nav.navigate(.toPanel(serverID))
    }
}
