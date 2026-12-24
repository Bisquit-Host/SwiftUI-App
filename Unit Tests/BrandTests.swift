import UIKit
import Testing
import BisquitoNet
@testable import Bisquit_Host

struct BrandTests {
    private let optionalKeys: Set = [
        "AlternateIcons", "AppStoreID", "ConsentLink", "DiscordLink", "StatusLink",
        "StripePublishableKey", "TelegramLink", "TestFlightLink"
    ]
    
    @Test func everyInfoPlistValueIsFilledIn() throws {
        let values = try #require(Bundle.main.object(forInfoDictionaryKey: "Brand") as? [String: String])
        
        for (key, value) in values {
            if !optionalKeys.contains(key) {
                #expect(!value.isEmpty, "\(key) is empty, check the brand's xcconfig")
            }
            
            #expect(!value.contains("$("), "\(key) wasn't expanded")
        }
    }
    
    @Test func linksAreValidURLs() {
        let links = [
            Brand.webURL, Brand.billingURL, Brand.panelURL, Brand.apiURL,
            Brand.termsURL, Brand.privacyURL, Brand.wikiURL
        ] + [
            Brand.consentURL, Brand.statusURL, Brand.telegramURL, Brand.discordURL, Brand.testflightURL
        ].compactMap(\.self)
        
        for link in links {
            #expect(URL(string: link)?.host()?.isEmpty == false, "\(link) is invalid")
        }
    }
    
    @Test func billingRequestsGoToTheBrandAPI() {
        #expect("https://" + BillingAPI.domain == Brand.apiURL)
    }
    
    /// BisquitoNet falls back to Bisquit's API when the key is missing, so every bundle that uses it needs one
    @Test(arguments: ["PlugIns/Widgets.appex", "Extensions/Intent.appex", "Watch/watchOS.app"])
    func embeddedBundleUsesTheBrandAPI(path: String) throws {
        let bundle = try #require(Bundle(url: Bundle.main.bundleURL.appending(path: path)))
        let domain = try #require(bundle.object(forInfoDictionaryKey: BillingAPI.infoPlistKey) as? String)
        #expect("https://" + domain == Brand.apiURL)
        
        let values = try #require(bundle.object(forInfoDictionaryKey: "Brand") as? [String: String])
        
        for (key, value) in values {
            #expect(optionalKeys.contains(key) || !value.isEmpty, "\(key) is empty in \(path)")
            #expect(!value.contains("$("), "\(key) wasn't expanded in \(path)")
        }
    }
    
    /// Live Activity tokens go to Bisquit's relay, which Calagopus hardcodes
    @Test func onlyBisquitSupportsLiveActivities() {
        #expect(Brand.supportsLiveActivities == Brand.id.hasPrefix("host.bisquit."))
    }
    
    @Test func backgroundTaskIsPermitted() throws {
        let ids = try #require(Bundle.main.object(forInfoDictionaryKey: "BGTaskSchedulerPermittedIdentifiers") as? [String])
        #expect(ids.contains(Brand.backgroundTaskID))
        
        // Released versions have already scheduled this exact ID
        if Brand.id.hasPrefix("host.bisquit.") {
            #expect(Brand.backgroundTaskID == "host.bisquit.Bisquit-Host.Background-Task")
        }
    }
    
    @Test func bundleIDStartsWithBrandID() throws {
        let bundleID = try #require(Bundle.main.bundleIdentifier)
        #expect(bundleID.hasPrefix(Brand.id))
    }
    
    @Test func everyAvailableIconHasAnImage() {
        for icon in Icon.available {
            #expect(UIImage(resource: icon.img).size != .zero)
        }
    }
    
    @Test func everyCurrencyIsSupported() {
        #expect(!BillingCurrency.brandCases.isEmpty)
        #expect(BillingCurrency.brandCases.count == Brand.currencyCodes.count)
        #expect(BillingCurrency.brandCases.contains(.brandDefault))
        #expect(BillingCurrency.brandCases.contains(.signupDefault))
    }
    
    @Test func appGroupIsAvailable() {
        #expect(FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Brand.appGroup) != nil)
    }
}
