import SwiftUI

/**
 View extensions for applying glass effects and modifiers.

 Provides convenient modifiers for applying glass UI styling
 to any SwiftUI view.

 # Usage Examples

 ```swift
 Text("Hello")
     .glassBackground()

 VStack {
     // content
 }
 .glassCard(cornerRadius: 20)

 Image(systemName: "star")
     .glassIconStyle()
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
extension View {

    /**
     Apply glass background with ultra-thin material.

     - Parameters:
       - material: Material intensity (default: .ultraThin)
       - cornerRadius: Corner radius (default: 16)
     - Returns: Modified view with glass background
     */
    func glassBackground(
        material: Material = .ultraThin,
        cornerRadius: CGFloat = 16
    ) -> some View {
        self
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(material)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.3),
                                .white.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    /**
     Apply glass card styling with padding.

     - Parameters:
       - padding: Internal padding (default: 16)
       - cornerRadius: Corner radius (default: 16)
     - Returns: Modified view as glass card
     */
    func glassCard(
        padding: CGFloat = 16,
        cornerRadius: CGFloat = 16
    ) -> some View {
        self
            .padding(padding)
            .glassBackground(cornerRadius: cornerRadius)
    }

    /**
     Apply glass icon styling for SF Symbols.

     - Parameters:
       - size: Icon size (default: .title2)
       - color: Icon color (default: .espresso)
     - Returns: Styled icon view
     */
    func glassIconStyle(
        size: Font = .title2,
        color: Color = .espresso
    ) -> some View {
        self
            .font(size)
            .foregroundStyle(color)
    }

    /**
     Apply glass overlay effect.

     - Parameters:
       - intensity: Overlay intensity 0-1 (default: 0.2)
     - Returns: View with glass overlay
     */
    func glassOverlay(intensity: Double = 0.2) -> some View {
        self.overlay {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            .white.opacity(intensity),
                            .clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    /**
     Apply glass border with gradient.

     - Parameters:
       - cornerRadius: Corner radius (default: 16)
       - lineWidth: Border width (default: 1)
     - Returns: View with glass border
     */
    func glassBorder(
        cornerRadius: CGFloat = 16,
        lineWidth: CGFloat = 1
    ) -> some View {
        self.overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.3),
                            .white.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: lineWidth
                )
        }
    }

    /**
     Apply glass shadow effect.

     - Parameters:
       - intensity: Shadow intensity 0-1 (default: 0.1)
       - radius: Shadow blur radius (default: 10)
     - Returns: View with glass shadow
     */
    func glassShadow(
        intensity: Double = 0.1,
        radius: CGFloat = 10
    ) -> some View {
        self.shadow(
            color: .black.opacity(intensity),
            radius: radius,
            x: 0,
            y: 5
        )
    }

    /**
     Apply interactive glass effect with press states.

     - Parameter action: Action to perform on tap
     - Returns: Interactive glass view
     */
    func glassInteractive(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            self
        }
        .buttonStyle(GlassButtonStyle())
    }

    /**
     Apply glass list row styling.

     - Returns: Styled list row
     */
    func glassListRow() -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
    }

    /**
     Apply conditional glass effect.

     - Parameter condition: Whether to apply effect
     - Returns: Conditionally styled view
     */
    func glassEffect(if condition: Bool) -> some View {
        Group {
            if condition {
                self.glassBackground()
            } else {
                self
            }
        }
    }

    /**
     Apply glass section header styling.

     - Returns: Styled section header
     */
    func glassSectionHeader() -> some View {
        self
            .font(.headline)
            .foregroundStyle(.primary)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
    }

    /**
     Apply loading placeholder with shimmer.

     - Parameter isLoading: Whether to show loading state
     - Returns: View with optional loading state
     */
    func glassLoading(_ isLoading: Bool) -> some View {
        self
            .redacted(reason: isLoading ? .placeholder : [])
            .modifier(isLoading ? AnyViewModifier(GlassShimmerEffect()) : AnyViewModifier(EmptyModifier()))
    }
}

/**
 Custom button style for glass interactions.
 */
struct GlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.glassSpring, value: configuration.isPressed)
    }
}

/**
 Type-erased modifier wrapper for conditional application.
 */
struct AnyViewModifier: ViewModifier {
    private let _body: (Content) -> AnyView

    init<M: ViewModifier>(_ modifier: M) {
        _body = { AnyView(modifier.body(content: $0 as! _ViewModifier_Content<M>)) }
    }

    func body(content: Content) -> some View {
        _body(content)
    }
}

struct EmptyModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
    }
}

#Preview("Glass Modifiers") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Glass Background")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Standard glass effect")
                        .glassBackground()
                        .padding(16)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Glass Card")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 8) {
                        Text("Card Title")
                            .font(.headline)
                        Text("With automatic padding")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .glassCard()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Glass Icons")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 20) {
                        Image(systemName: "cup.and.saucer.fill")
                            .glassIconStyle()

                        Image(systemName: "leaf.fill")
                            .glassIconStyle(color: .green)

                        Image(systemName: "flame.fill")
                            .glassIconStyle(size: .largeTitle, color: .orange)
                    }
                    .glassCard()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Interactive Glass")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        Image(systemName: "hand.tap.fill")
                            .glassIconStyle()

                        Text("Tap me!")
                            .font(.headline)
                    }
                    .padding()
                    .glassBackground()
                    .glassInteractive {
                        print("Tapped!")
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Loading State")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Loading content...")
                            .font(.headline)

                        Text("This shows the shimmer effect")
                            .font(.caption)
                    }
                    .glassCard()
                    .glassLoading(true)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Section Header")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Glass Section")
                        .glassSectionHeader()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Conditional Effect")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Effect applied")
                        .padding()
                        .glassEffect(if: true)

                    Text("No effect")
                        .padding()
                        .glassEffect(if: false)
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}
