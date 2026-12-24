import ScrechKit

struct ServerList: View {
    @Environment(ServerListVM.self) private var vm
    @EnvironmentObject private var store: ValueStore
    
    var body: some View {
        @Bindable var vm = vm
        
        VStack {
            ServerListTips()
            
            List {
                ForEach(vm.filteredServers) {
                    ServerCardParent($0)
                }
            }
        }
        .navigationTitle("Server List")
        .safariCover($vm.showBilling, url: Brand.billingURL)
        .navigationBarBackButtonHidden()
        .task {
            await vm.fetchServers(store.adminServerList)
        }
        .refreshable {
            await vm.fetchServers(store.adminServerList)
            store.adminServerList.toggle()
        }
    }
}

#Preview {
    ServerList()
        .padding()
        .glassBackgroundEffect()
        .environment(ServerListVM())
        .environment(NavState())
        .environmentObject(ValueStore())
}
