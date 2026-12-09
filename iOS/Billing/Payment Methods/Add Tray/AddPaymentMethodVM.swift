import Foundation
import BisquitoNet

@Observable
final class AddPaymentMethodVM {
    /// The method being added, pushed onto the tray's navigation stack
    var path: [PaymentMethodOption] = []
    var selectedOption: PaymentMethodOption?
    
    private(set) var isAdded = false
    private(set) var addedMethod: PaymentMethod?
    
    /// Content heights of the tray's pages, so the sheet fits the visible one
    var pageHeights: [String: Double] = [:]
    
    /// The tray can't be closed and the method can't be left while a card is being saved
    var isSaving = false
    
    var visiblePageID: String {
        if isAdded {
            return AddPaymentMethodPageID.added
        }
        
        return path.last?.rawValue ?? AddPaymentMethodPageID.options
    }
    
    func open(_ option: PaymentMethodOption) {
        path = [option]
    }
    
    /// The method is missing when the backend saved it before the app asked
    func finish(with method: PaymentMethod?) {
        isSaving = false
        addedMethod = method
        isAdded = true
    }
}
