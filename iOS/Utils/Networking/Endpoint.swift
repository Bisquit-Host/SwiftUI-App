struct Endpoint {
    static let bisquitHost = Brand.webURL
    static let bisquitTerms = Brand.termsURL
    static let bisquitPrivacy = Brand.privacyURL
    
    /// Nil when the brand needs no separate data processing consent
    static let bisquitConsent = Brand.consentURL
    
    static let bisquitPter = Brand.panelURL
    static let bisquitWiki = Brand.wikiURL
    static let testflight = Brand.testflightURL
    
    /// https://apps.apple.com/au/developer/sergei-saliukov/id1639409936
    static let moreAppsTopScrech = "https://apps.apple.com/au/developer/sergei-saliukov/id1639409936"
    
    /// Nil until the brand's app exists in App Store Connect
    static let updateApp = Brand.appStoreID.map { "https://apps.apple.com/app/id\($0)" }
}
