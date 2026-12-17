import ScrechKit
import StoreKit
import Calagopus

#if canImport(Appearance)
import Appearance
#endif

final class ValueStore: ObservableObject {
    // MARK: - Settings
    @AppStorage("settings_selexted_tab") var settingsSelectedTab: AppSettingsTab = .account
#if os(iOS)
    @AppStorage("home_selected_tab") var homeSelectedTab: HomeTab = .billing
#endif
    @AppStorage("big_ass_animations") var bigAssAnimations = true
    
    // MARK: - Billing
#if DEBUG
    @AppStorage("debug_override_billing_balance") var overrideBillingBalance = false
#endif
    
#if os(visionOS)
    //    @AppStorage("show_info") var showInfo = true
    @AppStorage("show_power_buttons") var showPowerButtons = true
#endif
    
#if os(watchOS) || os(visionOS)
    @AppStorage("tab_panel") var panelTab: PanelTab = .info
#endif
    @AppStorage("push_token") var pushToken: String?
    
    // MARK: - Server List/Card
    @AppStorage("compact_server_list") var compactServerList = false
    @AppStorage("server_card_description") var serverCardDescription = true
    @AppStorage("hide_server_names") var hideServerNames = false
    @Published var updateServers = false // Triggers server card update
#if os(iOS)
    @AppStorage("hide_status_bar") var hideStatusBar = false
#endif
#if canImport(Appearance)
    @AppStorage("color_theme") var appearance: Appearance = .system
#endif
    
    // MARK: - Auth
    @AppStorage("useBiometry") var useBiometry = false
    
    // MARK: - Console
    @AppStorage("spamEnabled") var spamEnabled = false
    @AppStorage("consoleFontSize") var consoleFontSize = 10.0
    @AppStorage("consoleMessengerDesign") var consoleMessengerDesign = false
    //    @AppStorage("coloredTextEnabled") var coloredTextEnabled = true
    //    @AppStorage("consoleFontDesign") var consoleFontDesign = 1
    
    // MARK: - Other
    @AppStorage("panel_mod_installer_provider") var panelModInstallerProvider = "modrinth"
    @AppStorage("panel_plugin_installer_provider") var panelPluginInstallerProvider = "modrinth"
    @AppStorage("panel_modpack_installer_provider") var panelModpackInstallerProvider = "modrinth"
    @AppStorage("panel_ai_agent_enabled") var panelAIAgentEnabled = true
    @AppStorage("storefront_country_code") var storefrontCountryCode: String?
    @AppStorage("showFullFilePath") var showFullFilePath = false
    @AppStorage("tabViewBouncesDown") var tabViewBouncesDown = true
    @AppStorage("rawStartupCommand") var rawStartupCommand = false
#if os(iOS)
    @AppStorage("currentIcon") var currentIcon: Icon = .def
    @AppStorage("lastInfoTab") var lastInfoTab: TabInfo = .relative
#endif
    
    // MARK: - Beta
    @AppStorage("dev_mode") var devMode = false
    @AppStorage("adminServerList") var adminServerList = false
    @AppStorage("widgetCpuUsage") var widgetCpuUsage = 0.0
    @AppStorage("widgetRamUsage") var widgetRamUsage = 0.0
    @AppStorage("saveMetrics") var saveMetrics = false
    
    @Published var accessToken = Keychain.load(key: "session_token") ?? Keychain.load(key: "access_token")
    
    func updateAccessToken() {
        accessToken = Keychain.load(key: "session_token") ?? Keychain.load(key: "access_token")
    }
    
}

#if os(iOS) || os(visionOS)
extension ValueStore {
    var panelSidebarBackgroundStyle: PanelSidebarBackgroundStyle {
        .glass
    }
}
#endif

// MARK: - AI agent availability
extension ValueStore {
    /// AIGC services in China mainland require a CAC filing, so the agent stays hidden on the Chinese storefront
    /// Hidden until the storefront is resolved; an empty code means there is no App Store account and the agent is allowed
    var isAIAgentRegionAllowed: Bool {
        guard let storefrontCountryCode else {
            return false
        }
        
        return storefrontCountryCode != "CHN"
    }
    
    var isAIAgentEnabled: Bool {
        panelAIAgentEnabled && isAIAgentRegionAllowed
    }
    
    @MainActor
    func observeStorefront() async {
        storefrontCountryCode = await Storefront.current?.countryCode ?? ""
        
        for await storefront in Storefront.updates {
            storefrontCountryCode = storefront.countryCode
        }
    }
}
