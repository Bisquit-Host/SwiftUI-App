import OSLog
import WebKit
import BisquitoNet

@Observable
final class StripeCardVM {
    enum Phase {
        case loading, ready, authenticating, failed
    }
    
    let page: WebPage
    private(set) var phase = Phase.loading
    private(set) var fields = StripeCardFields()
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    
    private var intent: StripeSetupIntent?
    
    /// Stripe already accepted the card, only the backend has to save it
    private var acceptedIntentID: String?
    
    var canSave: Bool {
        phase == .ready && !isSaving && (fields.isComplete || acceptedIntentID != nil)
    }
    
    init() {
        var configuration = WebPage.Configuration()
        configuration.websiteDataStore = .nonPersistent()
        page = WebPage(configuration: configuration)
    }
    
    func load(isDark: Bool, fontSize: Double, fieldHeight: Double) async {
        guard let origin = URL(string: StripeConfiguration.origin) else { return }
        
        phase = .loading
        fields = StripeCardFields()
        errorMessage = nil
        
        do {
            for try await event in page.load(html: StripeCardPage.html, baseURL: origin) where event == .finished {
                break
            }
            
            _ = try await page.callJavaScript(
                "await window.bisquit.setup(key, locale, isDark, fontSize, fieldHeight)",
                arguments: [
                    "key": StripeConfiguration.publishableKey,
                    "locale": Bundle.main.preferredLocalizations.first ?? "auto",
                    "isDark": isDark,
                    "fontSize": fontSize,
                    "fieldHeight": fieldHeight
                ]
            )
            
            phase = .ready
        } catch {
            guard !Task.isCancelled, !SystemAlert.isCancellation(error) else { return }
            
            phase = .failed
            Logger().error("Failed to load the Stripe form: \(error.localizedDescription)")
            return
        }
        
        await observeFields()
    }
    
    func restyle(isDark: Bool, fontSize: Double, fieldHeight: Double) async {
        guard phase != .loading, phase != .failed else { return }
        
        _ = try? await page.callJavaScript(
            "window.bisquit.restyle(isDark, fontSize, fieldHeight)",
            arguments: ["isDark": isDark, "fontSize": fontSize, "fieldHeight": fieldHeight]
        )
    }
    
    /// Returns nil when the card wasn't saved, `errorMessage` tells why
    func save() async -> PaymentMethod? {
        guard canSave, let accessToken = accessToken() else { return nil }
        
        isSaving = true
        errorMessage = nil
        
        defer {
            isSaving = false
            
            if phase == .authenticating {
                phase = .ready
            }
        }
        
        let api = PaymentMethodsAPI(accessToken: accessToken)
        
        do {
            if acceptedIntentID == nil {
                acceptedIntentID = try await acceptCard(api)
            }
            
            guard let acceptedIntentID else { return nil }
            return try await api.confirmStripeSetupIntent(acceptedIntentID)
        } catch {
            guard !SystemAlert.isCancellation(error) else { return nil }
            
            errorMessage = (error as? BillingAPIError)?.billingError?.detail ?? String(localized: "The card couldn't be saved")
            Logger().error("Failed to save the Stripe card: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Returns the setup intent once Stripe accepts the card, asking the bank for confirmation when needed
    private func acceptCard(_ api: PaymentMethodsAPI) async throws -> String? {
        let intent: StripeSetupIntent
        
        if let existing = self.intent {
            intent = existing
        } else {
            intent = try await api.createStripeSetupIntent()
            self.intent = intent
        }
        
        var result = try await callStripe("confirm", clientSecret: intent.clientSecret)
        
        if result.status == "requires_action" {
            phase = .authenticating
            result = try await callStripe("authenticate", clientSecret: intent.clientSecret)
            phase = .ready
        }
        
        guard result.status == "succeeded" else {
            errorMessage = result.error ?? String(localized: "The card couldn't be saved")
            return nil
        }
        
        return intent.setupIntentId
    }
    
    private func callStripe(_ function: String, clientSecret: String) async throws -> StripeSetupResult {
        let json = try await page.callJavaScript(
            "return await window.bisquit.\(function)(clientSecret)",
            arguments: ["clientSecret": clientSecret]
        )
        
        return try decode(StripeSetupResult.self, from: json)
    }
    
    /// The page answers on every change, or after 2 seconds so a closed form doesn't leave a pending call
    private func observeFields() async {
        while !Task.isCancelled {
            do {
                let json = try await page.callJavaScript(
                    "return await window.bisquit.next(version)",
                    arguments: ["version": fields.version]
                )
                
                let updated = try decode(StripeCardFields.self, from: json)
                
                if updated != fields {
                    fields = updated
                }
            } catch {
                guard !Task.isCancelled else { return }
                
                phase = .failed
                Logger().error("The Stripe form stopped responding: \(error.localizedDescription)")
                return
            }
        }
    }
    
    private func decode<T: Decodable>(_ type: T.Type, from json: Any?) throws -> T {
        guard let json = json as? String else {
            throw URLError(.cannotParseResponse)
        }
        
        return try JSONDecoder().decode(type, from: Data(json.utf8))
    }
}
