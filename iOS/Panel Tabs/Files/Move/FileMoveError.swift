import Foundation

enum FileMoveError: LocalizedError {
    case nothingMoved
    
    var errorDescription: String? {
        String(localized: "Files could not be moved")
    }
}
