import SwiftUI

/// Keeps the console at the newest line until the user scrolls away, and resumes once they return to the bottom
struct ConsoleAutoScrollModifier: ViewModifier {
    @State private var position = ScrollPosition(edge: .bottom)
    @State private var isFollowing = true
    
    /// Lines may arrive while the user is still scrolling, so stopping close to the bottom is enough
    private static let bottomTolerance = 40.0
    
    func body(content: Content) -> some View {
        content
            .scrollPosition($position)
            .defaultScrollAnchor(.bottom, for: .initialOffset)
            .onScrollPhaseChange { _, newPhase, context in
                switch newPhase {
                case .interacting:
                    isFollowing = false
                    
                case .idle:
                    isFollowing = Self.distanceToBottom(context.geometry) <= Self.bottomTolerance
                    
                    if isFollowing {
                        position.scrollTo(edge: .bottom)
                    }
                    
                default:
                    break
                }
            }
            .onScrollGeometryChange(for: [CGFloat].self) {
                [$0.contentSize.height, $0.containerSize.height, $0.contentInsets.bottom]
            } action: { _, _ in
                // Not animated, as rapid output would keep interrupting the animation
                guard isFollowing else { return }
                position.scrollTo(edge: .bottom)
            }
    }
    
    private static func distanceToBottom(_ geometry: ScrollGeometry) -> CGFloat {
        // The visible rect extends beneath the input bar, while the container size leaves it out
        geometry.contentSize.height + geometry.contentInsets.bottom - geometry.visibleRect.maxY
    }
}

extension View {
    func consoleAutoScroll() -> some View {
        modifier(ConsoleAutoScrollModifier())
    }
}
