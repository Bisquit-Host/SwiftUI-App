import SwiftUI

struct StripeCardFlipView: View, Animatable {
    var angle: Double
    let fields: StripeCardFields
    
    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }
    
    var body: some View {
        let isBack = angle > 90
        
        ZStack {
            StripeCardFrontView(fields)
                .opacity(isBack ? 0 : 1)
            
            StripeCardBackView(fields)
                .scaleEffect(x: -1)
                .opacity(isBack ? 1 : 0)
        }
#if os(visionOS)
        .rotation3DEffect(.degrees(angle), axis: .y)
#else
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
#endif
    }
}
