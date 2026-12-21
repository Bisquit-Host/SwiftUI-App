import SwiftUI

struct HomeTabView: View {
    @State private var dashboardVM = DashboardVM()
    @State private var securityTasks = SecurityTasks()
    @State private var selectedTab = VisionHomeTab.billing
    @Environment(NavState.self) private var nav
    @EnvironmentObject private var store: ValueStore
    
    @State private var sheetSettings = false
    @State private var sheetTopup = false
    
    var body: some View {
        @Bindable var nav = nav
        @Bindable var dashboardVM = dashboardVM
        
        ZStack {
            if store.accessToken?.isEmpty ?? true {
                NavigationStack {
                    LoginView()
                }
                .transition(.opacity)
                .zIndex(1)
            } else {
                TabView(selection: $selectedTab) {
                    Tab("Billing", systemImage: "creditcard", value: .billing) {
                        NavigationStack {
                            Dashboard()
                                .toolbar {
                                    if let balance = dashboardVM.balance {
                                        ToolbarItem(placement: .topBarLeading) {
                                            BillingDashboardBalance(balance) {
                                                sheetTopup = true
                                                
                                                // The cached balance is tappable before the user is loaded
                                                if dashboardVM.user == nil {
                                                    Task {
                                                        await dashboardVM.fetchUserInfo()
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    ToolbarItem(placement: .topBarTrailing) {
                                        Button("Settings", systemImage: "gear") {
                                            sheetSettings = true
                                        }
                                    }
                                }
                        }
                    }

                    Tab("Calagopus", systemImage: "externaldrive", value: .calagopus) {
                        NavigationStack(path: $nav.path) {
                            ServerListParent(showsSettingsToolbarItem: false)
                                .withNavDestinations()
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .environment(dashboardVM)
        .sheet($sheetSettings) {
            NavigationStack {
                SettingsView($dashboardVM.user)
                    .environment(dashboardVM)
            }
        }
        .sheet($sheetTopup) {
            NavigationStack {
                if let user = dashboardVM.user {
                    SheetTopup(user)
                        .environment(dashboardVM)
                } else {
                    ProgressView()
                        .navigationTitle("Finance stuff")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
        .onChange(of: store.accessToken) { _, accessToken in
            if accessToken?.isEmpty ?? true {
                dashboardVM.reset()
            }
        }
        .animation(.default, value: dashboardVM.user)
        .environment(securityTasks)
        .onFirstAppear {
            await securityTasks.startCheck()
        }
        .fullScreenCover($securityTasks.alertUpdate) {
            UpdateSheet()
        }
    }
}

#Preview {
    HomeTabView()
        .environment(NavState())
        .environmentObject(ValueStore())
}
