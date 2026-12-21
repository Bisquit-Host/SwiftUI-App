import Foundation
import BisquitoNet

@Observable
final class EmailVerificationVM {
    static let resendCooldown: TimeInterval = 60
    
    private(set) var isSending = false
    private(set) var lastSentDate: Date?
    
    var resendAvailableDate: Date? {
        lastSentDate?.addingTimeInterval(Self.resendCooldown)
    }
    
    func resend() async {
        guard !isSending, let accessToken = accessToken() else { return }
        
        isSending = true
        defer { isSending = false }
        
        guard await resendVerificationEmailAPI(accessToken: accessToken, onBillingError: SystemAlert.error) else {
            return
        }
        
        lastSentDate = .now
        SystemAlert.done("Verification email sent")
    }
}
