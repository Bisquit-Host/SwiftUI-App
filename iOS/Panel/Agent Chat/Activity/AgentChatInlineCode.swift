import SwiftUI

enum AgentChatInlineCode {
    /// Renders `backtick` spans in a monospaced font
    static func attributed(_ text: String) -> AttributedString {
        let parts = text.split(separator: "`", omittingEmptySubsequences: false)
        
        guard parts.count.isMultiple(of: 2) == false else {
            return AttributedString(text)
        }
        
        var result = AttributedString()
        
        for (index, part) in parts.enumerated() {
            var segment = AttributedString(String(part))
            
            if !index.isMultiple(of: 2) {
                segment.font = .caption.monospaced()
            }
            
            result += segment
        }
        
        return result
    }
}
