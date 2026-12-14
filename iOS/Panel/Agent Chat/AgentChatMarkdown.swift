import SwiftUI

/// Renders agent markdown for `Text`, which ignores block intents and would otherwise glue paragraphs and list items together
enum AgentChatMarkdown {
    static func render(_ markdown: String) -> AttributedString {
        let source = labelEmptyLinks(in: markdown)

        guard let parsed = try? AttributedString(
            markdown: source,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .full, failurePolicy: .returnPartiallyParsedIfPossible)
        ) else {
            return AttributedString(markdown)
        }

        var result = AttributedString()
        var previousBlock: PresentationIntent?
        var previousItem: Int?

        for run in parsed.runs {
            var fragment = AttributedString(parsed[run.range])
            let intent = run.presentationIntent

            if intent != previousBlock {
                let item = listItemIdentity(intent)

                if previousBlock != nil {
                    let isSameList = item != nil && previousItem != nil && listIdentity(intent) == listIdentity(previousBlock)

                    if item == nil || item != previousItem {
                        result += AttributedString(isSameList ? "\n" : "\n\n")
                    }
                }

                if let item, item != previousItem {
                    result += AttributedString(listPrefix(intent))
                }

                previousItem = item
                previousBlock = intent
            }

            if isHeader(intent) {
                fragment.font = .headline
            }
            
            if isCodeBlock(intent) {
                fragment.font = .body.monospaced()
            }

            if run.inlinePresentationIntent?.contains(.code) == true {
                // Monospaced glyphs look larger than body text at the same size
                fragment.font = .callout.monospaced()
            }

            result += fragment
        }

        return result
    }

    /// Turns `[](url)` citations into `[host](url)` so they don't render as empty brackets
    private static func labelEmptyLinks(in markdown: String) -> String {
        markdown.replacing(#/\[\]\((https?://[^)\s]+)\)/#) { match in
            let url = String(match.output.1)
            let host = URL(string: url)?.host() ?? url

            return "[\(host)](\(url))"
        }
    }

    private static func listItemIdentity(_ intent: PresentationIntent?) -> Int? {
        intent?.components.first { $0.kind.isListItem }?.identity
    }

    private static func listIdentity(_ intent: PresentationIntent?) -> Int? {
        intent?.components.first {
            switch $0.kind {
            case .orderedList, .unorderedList: true
            default: false
            }
        }?.identity
    }

    private static func listPrefix(_ intent: PresentationIntent?) -> String {
        guard let components = intent?.components else { return "" }

        let depth = components.filter {
            switch $0.kind {
            case .orderedList, .unorderedList: true
            default: false
            }
        }.count

        let indent = String(repeating: "    ", count: max(depth - 1, 0))

        for component in components {
            switch component.kind {
            case .listItem(let ordinal):
                let isOrdered = components.contains {
                    if case .orderedList = $0.kind { true } else { false }
                }

                return indent + (isOrdered ? "\(ordinal). " : "• ")

            default:
                continue
            }
        }

        return ""
    }

    private static func isHeader(_ intent: PresentationIntent?) -> Bool {
        intent?.components.contains {
            if case .header = $0.kind { true } else { false }
        } ?? false
    }
    
    private static func isCodeBlock(_ intent: PresentationIntent?) -> Bool {
        intent?.components.contains {
            if case .codeBlock = $0.kind { true } else { false }
        } ?? false
    }
}

private extension PresentationIntent.Kind {
    var isListItem: Bool {
        if case .listItem = self { true } else { false }
    }
}
