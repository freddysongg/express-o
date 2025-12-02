import SwiftUI

/**
 Glass morphism animation effects and transitions.

 Provides reusable animations for glass UI components including
 morphing effects, fade transitions, and scale animations.

 # Usage Examples

 ```swift
 Text("Hello")
     .modifier(GlassMorphEffect(isActive: true))

 view.transition(.glassFade)

 withAnimation(.glassSpring) {
     isPresented = true
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */

/**
 Glass morphing effect modifier.

 Creates a pulsing glow effect around glass components.
 */
struct GlassMorphEffect: ViewModifier {
    let isActive: Bool
    @State private var animationPhase = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                if isActive && !reduceMotion {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.6),
                                    .white.opacity(0.2),
                                    .white.opacity(0.6)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .opacity(animationPhase)
                        .onAppear {
                            withAnimation(
                                .easeInOut(duration: 2)
                                .repeatForever(autoreverses: true)
                            ) {
                                animationPhase = 1.0
                            }
                        }
                }
            }
    }
}

/**
 Shimmer effect for loading states.
 */
struct GlassShimmerEffect: ViewModifier {
    @State private var animationPhase = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content
                .overlay {
                    GeometryReader { geometry in
                        LinearGradient(
                            colors: [
                                .clear,
                                .white.opacity(0.3),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 0.3)
                        .offset(x: geometry.size.width * animationPhase)
                        .blendMode(.overlay)
                    }
                }
                .onAppear {
                    withAnimation(
                        .linear(duration: 1.5)
                        .repeatForever(autoreverses: false)
                    ) {
                        animationPhase = 1.0
                    }
                }
        }
    }
}

/**
 Breathing glow effect for active states.
 */
struct GlassBreathingEffect: ViewModifier {
    @State private var glowIntensity = 0.3
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .shadow(
                color: .espresso.opacity(glowIntensity),
                radius: 20,
                x: 0,
                y: 0
            )
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(
                    .easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
                ) {
                    glowIntensity = 0.8
                }
            }
    }
}

/**
 Ripple effect for button taps.
 */
struct GlassRippleEffect: View {
    let origin: CGPoint
    @State private var scale = 0.1
    @State private var rippleOpacity = 1.0

    var body: some View {
        Circle()
            .fill(.white.opacity(rippleOpacity))
            .frame(width: 20, height: 20)
            .scaleEffect(scale)
            .position(origin)
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    scale = 10
                    rippleOpacity = 0
                }
            }
    }
}

/**
 Custom transitions for glass components.
 */
extension AnyTransition {
    /**
     Fade transition with blur effect.
     */
    static var glassFade: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.95)),
            removal: .opacity.combined(with: .scale(scale: 1.05))
        )
    }

    /**
     Slide transition with glass morphing.
     */
    static var glassSlide: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    /**
     Scale transition with material fade.
     */
    static var glassScale: AnyTransition {
        .scale(scale: 0.8).combined(with: .opacity)
    }

    /**
     Bottom sheet presentation transition.
     */
    static var glassBottomSheet: AnyTransition {
        .move(edge: .bottom).combined(with: .opacity)
    }
}

/**
 Predefined animation curves for glass effects.
 */
extension Animation {
    /**
     Smooth spring animation for glass interactions.
     */
    static var glassSpring: Animation {
        .spring(response: 0.3, dampingFraction: 0.7, blendDuration: 0)
    }

    /**
     Snappy spring for immediate feedback.
     */
    static var snappySpring: Animation {
        .spring(response: 0.2, dampingFraction: 0.6, blendDuration: 0)
    }

    /**
     Quick bounce for button presses.
     */
    static var glassBounce: Animation {
        .spring(response: 0.25, dampingFraction: 0.6, blendDuration: 0)
    }

    /**
     Smooth ease for fades and morphs.
     */
    static var glassEase: Animation {
        .easeInOut(duration: 0.3)
    }

    /**
     Slow morph for background transitions.
     */
    static var glassMorph: Animation {
        .easeInOut(duration: 0.6)
    }
}

/**
 View extension for applying glass animations.
 */
/**
 Glass appearance animation effect.

 Animates opacity and scale when view appears.
 */
struct GlassAppearEffect: ViewModifier {
    let delay: Double
    @State private var opacity: Double = 0
    @State private var scale: Double = 0.9
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content
                .opacity(opacity)
                .scaleEffect(scale)
                .onAppear {
                    withAnimation(.glassSpring.delay(delay)) {
                        opacity = 1.0
                        scale = 1.0
                    }
                }
        }
    }
}

extension View {
    /**
     Apply glass morph effect.
     */
    func glassMorph(isActive: Bool = true) -> some View {
        modifier(GlassMorphEffect(isActive: isActive))
    }

    /**
     Apply shimmer loading effect.
     */
    func glassShimmer() -> some View {
        modifier(GlassShimmerEffect())
    }

    /**
     Apply breathing glow effect.
     */
    func glassBreathing() -> some View {
        modifier(GlassBreathingEffect())
    }

    /**
     Animated glass appearance.
     */
    func glassAppear(delay: Double = 0) -> some View {
        modifier(GlassAppearEffect(delay: delay))
    }
}

#Preview("Morph Effect") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 40) {
            GlassCard {
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.largeTitle)
                        .foregroundStyle(.espresso)

                    Text("Morphing Effect")
                        .font(.headline)

                    Text("Watch the pulsing border glow")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .glassMorph()

            GlassCard {
                VStack(spacing: 12) {
                    Image(systemName: "circle.dotted")
                        .font(.largeTitle)
                        .foregroundStyle(.espresso)

                    Text("Breathing Effect")
                        .font(.headline)

                    Text("Gentle glow animation")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .glassBreathing()
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Shimmer Effect") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 20) {
            ForEach(0..<3) { _ in
                GlassCard {
                    HStack {
                        Circle()
                            .fill(.secondary.opacity(0.2))
                            .frame(width: 50, height: 50)

                        VStack(alignment: .leading, spacing: 8) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(.secondary.opacity(0.2))
                                .frame(height: 16)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(.secondary.opacity(0.2))
                                .frame(width: 150, height: 12)
                        }

                        Spacer()
                    }
                }
                .glassShimmer()
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Transitions") {
    struct TransitionPreview: View {
        @State private var showCard = false

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    GlassButton(title: "Toggle Card") {
                        showCard.toggle()
                    }

                    if showCard {
                        GlassCard {
                            VStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(.espresso)

                                Text("Card Appeared!")
                                    .font(.headline)
                            }
                        }
                        .transition(.glassScale)
                    }
                }
                .padding()
            }
        }
    }

    return TransitionPreview()
        .preferredColorScheme(.dark)
}
