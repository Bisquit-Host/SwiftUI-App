import ScrechKit
import AppIntents

struct HomeView: View {
    @State private var securityTasks = SecurityTasks()
    @State private var dashboardVM = DashboardVM()
    @Environment(NavState.self) private var nav
    @EnvironmentObject private var store: ValueStore
    @Environment(\.colorScheme) private var colorScheme

    @State private var preselectedTopupProviderID: String?
    
    @State private var sheetSettings = false
    @State private var sheetTopup = false
    @State private var sheetAgentChat = false
    @State private var isTopupPending = false
    
    var body: some View {
        @Bindable var nav = nav
        @Bindable var dashboardVM = dashboardVM
        
        NavigationStack(path: $nav.path) {
            ZStack {
                if store.accessToken?.isEmpty ?? true {
                    LoginView()
                        .transition(.opacity)
                        .zIndex(1)
                } else {
                    TabView(selection: $store.homeSelectedTab) {
                        Tab("Billing", systemImage: "creditcard", value: .billing) {
                            HomeTabView()
                        }
                        
                        Tab("Calagopus", systemImage: "externaldrive", value: .calagopus) {
                            CalagopusHomeView()
                        }
                        
                        //                        if #available(anyAppleOS 27, *) {
                        //                            Tab("Codex", systemImage: "siri", value: .codex, role: .prominent) {
                        //                                AgentChatView(showsDismissButton: false)
                        //                            }
                        //                        }
                    }
                    .transition(.opacity)
                }
            }
            .withNavDestinations()
            .toolbar {
                if showsBillingToolbar, let balance = dashboardVM.balance {
                    ToolbarItem(placement: .topBarLeading) {
                        BillingDashboardBalance(balance) {
                            preselectedTopupProviderID = nil
                            sheetTopup = true
                            
                            // The cached balance is tappable before the user is loaded
                            if dashboardVM.user == nil {
                                refreshBillingUser()
                            }
                        }
                    }
                }
                
                // The server list's own toolbar isn't shown inside the tab view
                if showsBillingToolbar, store.homeSelectedTab == .calagopus, store.isAIAgentEnabled {
                    ToolbarItem(placement: .topBarTrailing) {
                        AgentChatButton($sheetAgentChat)
                    }
                    
                    ToolbarSpacer(.fixed, placement: .topBarTrailing)
                }
                
                if showsBillingToolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SFButton("gear") {
                            sheetSettings = true
                        }
                        .semibold()
                    }
                }
            }
        }
        .environment(dashboardVM)
        .sheet(isPresented: $sheetSettings, onDismiss: presentPendingTopup) {
            NavigationStack {
                SettingsView($dashboardVM.user)
                    .environment(dashboardVM)
            }
#if canImport(Appearance)
            .modifier(AppearancePreferenceModifier(presentingColorScheme: colorScheme))
#endif
        }
        .fullScreenCover(isPresented: $sheetAgentChat, onDismiss: presentPendingTopup) {
            NavigationStack {
                AgentChatView()
            }
        }
        .sheet($sheetTopup) {
            NavigationStack {
                if let user = dashboardVM.user {
                    SheetTopup(user, preselectedProviderID: preselectedTopupProviderID)
                        .environment(dashboardVM)
                } else {
                    ProgressView()
                        .navigationTitle("Finance stuff")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
        .onAppIntentExecution(OpenBalanceTopupIntent.self) {
            preselectedTopupProviderID = $0.target.id
            presentTopup()
            refreshBillingUser()
        }
        .task(id: store.accessToken) {
            await loadBillingUser()
        }
        .task {
            handlePendingHomeScreenQuickAction()
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: HomeScreenQuickAction.topupNotification) {
                showTopupFromQuickAction()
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
    
    private var showsBillingToolbar: Bool {
        !(store.accessToken?.isEmpty ?? true)
    }
    
    private func refreshBillingUser() {
        Task {
            await loadBillingUser()
        }
    }
    
    private func loadBillingUser() async {
        guard showsBillingToolbar else {
            dashboardVM.reset()
            return
        }
        
        await dashboardVM.fetchUserInfo {
            _ = deleteBillingSessionToken()
            store.accessToken = nil
            store.updateAccessToken()
        }
    }
    
    private func handlePendingHomeScreenQuickAction() {
        guard let shortcutItem = AppDelegate.pendingShortcutItem else {
            return
        }
        
        AppDelegate.pendingShortcutItem = nil
        
        guard HomeScreenQuickAction.isTopup(shortcutItem) else {
            return
        }
        
        showTopupFromQuickAction()
    }
    
    private func showTopupFromQuickAction() {
        guard showsBillingToolbar else {
            return
        }
        
        store.homeSelectedTab = .billing
        preselectedTopupProviderID = nil
        presentTopup()
        refreshBillingUser()
    }
    
    private func presentTopup() {
        guard sheetSettings || sheetAgentChat else {
            sheetTopup = true
            return
        }
        
        // Only one sheet can be presented at a time, so wait for the current one to close
        isTopupPending = true
        sheetSettings = false
        sheetAgentChat = false
    }
    
    private func presentPendingTopup() {
        guard isTopupPending else {
            return
        }
        
        isTopupPending = false
        sheetTopup = true
    }
}

#Preview {
    HomeView()
        .environment(NavState())
        .environmentObject(ValueStore())
}
