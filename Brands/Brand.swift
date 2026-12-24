import Foundation

/// Values of the brand the app was built for
///
/// They come from the brand's xcconfig through the `Brand` dictionary in Info.plist
/// Extensions only carry the keys they use
nonisolated enum Brand {
    static let name = value("Name")
    static let id = value("ID")
    static let appGroup = value("AppGroup")
    static let urlScheme = value("URLScheme")
    static let topupProductID = value("TopupProductID")
    static let feedbackEmail = value("FeedbackEmail")
    static let hCaptchaSiteKey = value("HCaptchaSiteKey")
    static let currencyCodes = value("Currencies").split(separator: " ").map(String.init)
    static let backgroundTaskID = value("BackgroundTaskID")
    
    /// Off for brands without a server that updates them
    static let supportsLiveActivities = Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities") as? Bool ?? false
    
    // MARK: - Domains
    static let webDomain = value("WebDomain")
    static let billingDomain = value("BillingDomain")
    
    static let webURL = "https://" + webDomain
    static let billingURL = "https://" + billingDomain
    static let panelURL = "https://" + value("PanelDomain")
    static let apiURL = "https://" + value("APIDomain")
    
    // MARK: - Links
    static let termsURL = "https://" + value("TermsLink")
    static let privacyURL = "https://" + value("PrivacyLink")
    static let wikiURL = "https://" + value("WikiLink")
    static let consentURL = link("ConsentLink")
    static let statusURL = link("StatusLink")
    static let telegramURL = link("TelegramLink")
    static let discordURL = link("DiscordLink")
    static let testflightURL = link("TestFlightLink")
    
    // MARK: - Optional
    /// Nil until the brand's app exists in App Store Connect
    static let appStoreID = optionalValue("AppStoreID").flatMap(Int.init)
    
    /// The card form stays hidden without a key
    static let stripePublishableKey = optionalValue("StripePublishableKey") ?? ""
    
    static let alternateIcons = (optionalValue("AlternateIcons") ?? "").split(separator: " ").map(String.init)
    
    private static let values = Bundle.main.object(forInfoDictionaryKey: "Brand") as? [String: String] ?? [:]
    
    private static func value(_ key: String) -> String {
        guard let value = optionalValue(key) else {
            preconditionFailure("Brand.\(key) is missing from Info.plist, check the brand's xcconfig")
        }
        
        return value
    }
    
    private static func optionalValue(_ key: String) -> String? {
        guard let value = values[key], !value.isEmpty else {
            return nil
        }
        
        return value
    }
    
    private static func link(_ key: String) -> String? {
        optionalValue(key).map { "https://" + $0 }
    }
}
