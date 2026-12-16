import ScrechKit
import OSLog

struct AppContainer: View {
    @State private var vm = ServerListVM()
    
#if os(iOS) || os(visionOS)
    @State private var billingOAuth = OAuthVM()
    @State private var biometry = BiometryVM()
    @State private var confetti = ConfettiVM()
#endif
    
#if os(iOS)
    @State private var panelSignIn = PanelSignInVM()
    @State private var mcpAuthorization = AgentMCPAuthorizationVM()
    @Environment(\.openURL) private var openURL
#endif
    
    @EnvironmentObject private var store: ValueStore
    
    var body: some View {
#if os(iOS) || os(visionOS)
        @Bindable var billingOAuth = billingOAuth
#endif
        
#if os(iOS)
        @Bindable var panelSignIn = panelSignIn
        @Bindable var mcpAuthorization = mcpAuthorization
#endif
        Group {
#if os(iOS)
#if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-showIntro") {
                Intro()
            } else {
                HomeView()
            }
#else
            HomeView()
#endif
#else
            HomeTabView()
#endif
        }
        .environment(vm)
#if os(iOS) || os(visionOS)
        .onContinueUserActivity(NSUserActivityTypeBrowsingWeb, perform: handleUniversalLinkActivity)
        .environment(billingOAuth)
        .environment(biometry)
        .confettiOverlay()
        .environment(confetti)
        .sheet($billingOAuth.showTwoFASheet) {
            NavigationStack {
                Login2FASheet(code: $billingOAuth.twoFACode, isVerifying: $billingOAuth.isVerifyingTwoFA) {
                    await billingOAuth.verify2FA()
                }
                .padding()
                .navigationTitle("Enter 2FA code")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
#endif
#if os(iOS)
        .statusBarHidden(store.hideStatusBar)
#endif
#if canImport(Appearance)
        .modifier(AppearancePreferenceModifier())
#endif
        .onOpenURL {
            handleIncomingURL($0)
        }
#if os(iOS) || os(visionOS)
        .onAppear {
            billingOAuth.onAuthTokenChanged = { [store] in
                store.updateAccessToken()
            }
        }
#endif
#if os(iOS)
        .onChange(of: store.accessToken) { _, accessToken in
            panelSignIn.resume(accessToken: accessToken)
        }
        .alert(panelSignIn.confirmationTitle, isPresented: $panelSignIn.isShowingConfirmation) {
            AsyncButton("Sign in", action: approvePanelSignIn)
            Button("Cancel", role: .cancel, action: panelSignIn.cancel)
        } message: {
            Text(panelSignIn.confirmationMessage)
        }
        .alert("Panel Sign In Failed", isPresented: $panelSignIn.isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(panelSignIn.errorMessage)
        }
        .sheet(isPresented: $mcpAuthorization.isPresented, onDismiss: mcpAuthorization.cancel) {
            NavigationStack {
                AgentMCPAuthorizationView()
            }
            .environment(mcpAuthorization)
            .presentationDetents([.medium, .large])
        }
#endif
    }
    
    private func handleIncomingURL(_ url: URL) {
        Logger().info("🔗 Deeplink: \(url)")
        
#if os(iOS)
        if mcpAuthorization.handle(url) {
            return
        }
        
        if panelSignIn.handle(url, accessToken: store.accessToken) {
            return
        }
#endif
        
#if os(iOS) || os(visionOS)
        billingOAuth.handleCallback(url) {
            store.updateAccessToken()
        }
#endif
    }
    
#if os(iOS) || os(visionOS)
    private func handleUniversalLinkActivity(_ activity: NSUserActivity) {
        guard let url = activity.webpageURL else {
            Logger().error("🔗 Universal link missing URL")
            return
        }
        
        Logger().info("🔗 Universal link: \(url)")
        handleIncomingURL(url)
    }
    
#endif
    
#if os(iOS)
    private func approvePanelSignIn() async {
        guard let redirectURL = await panelSignIn.approve(accessToken: store.accessToken) else {
            return
        }
        
        openURL(redirectURL)
    }
#endif
}
