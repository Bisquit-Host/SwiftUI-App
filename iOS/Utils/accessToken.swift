import Calagopus

nonisolated private let billingSessionTokenKey = "session_token"
nonisolated private let legacyAccessTokenKey = "access_token"
nonisolated let billingServicesCacheKey = "billing_services_cache"
nonisolated let billingBalanceCacheKey = "billing_balance_cache"

nonisolated func accessToken() -> String? {
    if let sessionToken = Keychain.load(key: billingSessionTokenKey), !sessionToken.isEmpty {
        return sessionToken
    }
    
    if let legacyAccessToken = Keychain.load(key: legacyAccessTokenKey), !legacyAccessToken.isEmpty {
        return legacyAccessToken
    }
    
    Logger().error("Session token not found")
    return nil
}

nonisolated func saveBillingSessionToken(_ token: String) {
#if os(iOS) || os(visionOS) || os(watchOS)
    PanelSessionStore.delete()
#endif
    
    clearBillingCache()
    
    Keychain.save(token, forKey: billingSessionTokenKey)
    Keychain.delete(key: legacyAccessTokenKey)
    
#if os(iOS) || os(visionOS) || os(watchOS)
    Task {
        await PanelSessionCoordinator.shared.clear()
        
        do {
            _ = try await PanelSessionCoordinator.shared.credential(forceRefresh: true)
        } catch {
            Logger().error("Panel session exchange failed: \(error.localizedDescription)")
        }
    }
#endif
}

@discardableResult
nonisolated func deleteBillingSessionToken() -> Bool {
    let deletedSessionToken = Keychain.delete(key: billingSessionTokenKey)
    let deletedLegacyToken = Keychain.delete(key: legacyAccessTokenKey)
    
    clearBillingCache()
    
#if os(iOS) || os(visionOS) || os(watchOS)
    deletePanelSession()
#endif
    
    return deletedSessionToken || deletedLegacyToken
}

/// Cached billing data belongs to the session it was loaded with
nonisolated private func clearBillingCache() {
    UserDefaults.standard.removeObject(forKey: billingServicesCacheKey)
    UserDefaults.standard.removeObject(forKey: billingBalanceCacheKey)
}
