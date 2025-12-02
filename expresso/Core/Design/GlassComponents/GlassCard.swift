import SwiftUI

/**
 A glass morphism card component with blur and vibrancy effects.

 This component uses iOS 18's native material effects to create a modern
 glass card appearance. The card features:
 - Ultra-thin material background with blur
 - Subtle border with low opacity
 - Rounded corners
 - Shadow for depth
 - Adaptive color scheme support

 # Usage Example

 ```swift
 GlassCard {
     VStack {
         Text("Card Title")
             .font(.headline)
         Text("Card content goes here")
             .font(.body)
     }
 }
 ```

 You can customize padding and corner radius:

 ```swift
 GlassCard(cornerRadius: 20, padding: 24) {
     Text("Custom card")
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct GlassCard<Content: View>: View {

    /**
     Corner radius for the card.
     */
    let cornerRadius: CGFloat

    /**
     Internal padding for card content.
     */
    let padding: CGFloat

    /**
     Card content builder.
     */
    let content: () -> Content

    /**
     Initializes a glass card with custom styling.

     - Parameters:
       - cornerRadius: Corner radius (default: 16)
       - padding: Internal content padding (default: 16)
       - content: Card content builder
     */
    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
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
}

/**
 Alternative glass card with thick material for more prominent sections.
 */
struct GlassCardThick<Content: View>: View {
    let cornerRadius: CGFloat
    let padding: CGFloat
    let content: () -> Content

    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.thickMaterial)
                    .shadow(color: .black.opacity(0.15), radius: 15, x: 0, y: 8)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.4),
                                .white.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

/**
 Interactive glass card with hover and press states.
 */
struct InteractiveGlassCard<Content: View>: View {
    let cornerRadius: CGFloat
    let padding: CGFloat
    let action: () -> Void
    let content: () -> Content

    @State private var isPressed = false

    init(
        cornerRadius: CGFloat = 16,
        padding: CGFloat = 16,
        action: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.action = action
        self.content = content
    }

    var body: some View {
        Button(action: action) {
            content()
                .padding(padding)
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                        .shadow(
                            color: .black.opacity(isPressed ? 0.05 : 0.1),
                            radius: isPressed ? 5 : 10,
                            x: 0,
                            y: isPressed ? 2 : 5
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(isPressed ? 0.4 : 0.3),
                                    .white.opacity(isPressed ? 0.2 : 0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.linear(duration: 0)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.snappySpring) {
                        isPressed = false
                    }
                }
        )
        .accessibilityAddTraits(.isButton)
    }
}

#Preview("Standard Glass Card") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 20) {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.title2)
                            .foregroundStyle(.espresso)

                        Spacer()

                        Text("Today")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text("Ethiopian Yirgacheffe")
                        .font(.headline)

                    Text("Light roast with floral notes and citrus acidity. Perfect for pour over.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        Label("V60", systemImage: "drop.fill")
                        Spacer()
                        Label("3:00", systemImage: "clock.fill")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            GlassCardThick {
                VStack(spacing: 12) {
                    Text("Thick Material Card")
                        .font(.headline)

                    Text("This variant uses .thickMaterial for more prominent sections.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            InteractiveGlassCard(action: {}) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.espresso)

                    Text("Interactive Card")
                        .font(.headline)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 20) {
            GlassCard {
                Text("Light Mode Card")
                    .font(.headline)
            }

            GlassCardThick {
                Text("Thick Material")
                    .font(.headline)
            }
        }
        .padding()
    }
    .preferredColorScheme(.light)
}
