import SwiftUI

enum Icon: String, Identifiable, CaseIterable {
    case def, cool, love, streamer, coin
    
    /// Icons the current brand ships with
    static let available = allCases.filter {
        $0 == .def || Brand.alternateIcons.contains($0.rawValue)
    }
    
    var id: String { rawValue }
    
    /// Looked up by name, because brands without alternate icons don't have the generated symbols
    var img: ImageResource {
        let name = switch self {
        case .def:      "Default Icon"
        case .cool:     "Cool Icon"
        case .love:     "Love Icon"
        case .streamer: "Streamer Icon"
        case .coin:     "Coin Icon"
        }
        
        return ImageResource(name: name, bundle: .main)
    }
}
