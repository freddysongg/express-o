import SwiftUI

/**
 A glass morphism button component with interactive states.

 Features:
 - Ultra-thin material background with blur
 - Scale and opacity animations on press
 - Optional icon support
 - Haptic feedback on interaction
 - Accessible label support
 - Multiple size variants

 # Usage Examples

 ```swift
 GlassButton(icon: "plus.circle.fill") {
     print("Button tapped")
 }

 GlassButton(title: "Add Brew", icon: "cup.and.saucer.fill") {
     addNewBrew()
 }

 GlassButton(title: "Save", style: .primary) {
     save()
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct GlassButton: View {

    /**
     Button style variants.
     */
    enum Style {
        case standard
        case primary
        case destructive
    }

    /**
     Button size variants.
     */
    enum Size {
        case small
        case medium
        case large

        var padding: EdgeInsets {
            switch self {
            case .small:
                return EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
            case .medium:
                return EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
            case .large:
                return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
            }
        }

        var cornerRadius: CGFloat {
            switch self {
            case .small: return 12
            case .medium: return 14
            case .large: return 16
            }
        }

        var iconSize: Font {
            switch self {
            case .small: return .callout
            case .medium: return .title3
            case .large: return .title2
            }
        }
    }

    let title: String?
    let icon: String?
    let style: Style
    let size: Size
    let action: () -> Void

    @State private var isPressed = false
    @Environment(\.colorScheme) private var colorScheme

    /**
     Creates a glass button.

     - Parameters:
       - title: Optional button text
       - icon: Optional SF Symbol name
       - style: Visual style (default: .standard)
       - size: Button size (default: .medium)
       - action: Action to perform on tap
     */
    init(
        title: String? = nil,
        icon: String? = nil,
        style: Style = .standard,
        size: Size = .medium,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: handleTap) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(size.iconSize)
                }

                if let title {
                    Text(title)
                        .font(.headline)
                }
            }
            .foregroundStyle(foregroundColor)
            .padding(size.padding)
            .background {
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .fill(backgroundMaterial)
                    .shadow(
                        color: shadowColor,
                        radius: isPressed ? 5 : 10,
                        x: 0,
                        y: isPressed ? 2 : 5
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .strokeBorder(borderGradient, lineWidth: 1)
            }
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .opacity(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius))
        .accessibilityLabel(title ?? "Button")
        .accessibilityAddTraits(.isButton)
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
    }

    private var backgroundMaterial: Material {
        switch style {
        case .standard:
            return .ultraThinMaterial
        case .primary, .destructive:
            return .regularMaterial
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .standard:
            return .primary
        case .primary:
            return .espresso
        case .destructive:
            return .red
        }
    }

    private var shadowColor: Color {
        switch style {
        case .standard:
            return .black.opacity(0.1)
        case .primary:
            return .espresso.opacity(0.2)
        case .destructive:
            return .red.opacity(0.2)
        }
    }

    private var borderGradient: LinearGradient {
        LinearGradient(
            colors: [
                .white.opacity(isPressed ? 0.4 : 0.3),
                .white.opacity(isPressed ? 0.2 : 0.1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func handleTap() {
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif

        action()
    }
}

/**
 Circular glass button variant for icon-only buttons.
 */
struct GlassCircleButton: View {
    let icon: String
    let size: CGFloat
    let iconScale: CGFloat
    let action: () -> Void

    @State private var isPressed = false

    init(
        icon: String,
        size: CGFloat = 44,
        iconScale: CGFloat = 1.0,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.size = size
        self.iconScale = iconScale
        self.action = action
    }

    var body: some View {
        Button(action: handleTap) {
            Image(systemName: icon)
                .font(.system(size: size * 0.25 * iconScale, weight: .semibold)) 
                .foregroundStyle(.primary)
                .frame(width: size, height: size)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                .scaleEffect(isPressed ? 0.92 : 1.0)
                .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isPressed)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(icon)
        .accessibilityAddTraits(.isButton)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in 
                    withAnimation(.linear(duration: 0)) { isPressed = true }
                }
                .onEnded { _ in 
                    withAnimation(.snappySpring) { isPressed = false }
                }
        )
    }

    private func handleTap() {
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif

        action()
    }
}

/**
 Pill-shaped glass button for tags and filters.
 */
struct GlassPillButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background {
                    ZStack {
                        if isSelected {
                            Capsule()
                                .fill(.espresso.gradient)
                        } else {
                            Capsule()
                                .fill(.white.opacity(0.1)) // Optimized from material
                        }
                    }
                    .shadow(
                        color: .black.opacity(0.1),
                        radius: isPressed ? 3 : 6,
                        x: 0,
                            y: isPressed ? 1 : 3
                        )
                }
                .overlay {
                    Capsule()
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
                .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .clipShape(Capsule())
        .accessibilityLabel(title)
        .accessibilityAddTraits([.isButton, isSelected ? .isSelected : []])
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
    }
}

#Preview("Button Styles") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text("Standard Buttons")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                GlassButton(icon: "plus.circle.fill") { }
                GlassButton(title: "Add Brew", icon: "cup.and.saucer.fill") { }
                GlassButton(title: "Standard Button") { }
            }

            Divider()

            VStack(spacing: 16) {
                Text("Primary Style")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                GlassButton(title: "Save", icon: "checkmark", style: .primary) { }
                GlassButton(title: "Primary Action", style: .primary) { }
            }

            Divider()

            VStack(spacing: 16) {
                Text("Destructive Style")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                GlassButton(title: "Delete", icon: "trash", style: .destructive) { }
            }

            Divider()

            VStack(spacing: 16) {
                Text("Sizes")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                GlassButton(title: "Small", size: .small) { }
                GlassButton(title: "Medium", size: .medium) { }
                GlassButton(title: "Large", size: .large) { }
            }

            Divider()

            VStack(spacing: 16) {
                Text("Circle Buttons")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    GlassCircleButton(icon: "heart.fill") { }
                    GlassCircleButton(icon: "star.fill") { }
                    GlassCircleButton(icon: "plus") { }
                    GlassCircleButton(icon: "magnifyingglass") { }
                }
            }

            Divider()

            VStack(spacing: 16) {
                Text("Pill Buttons")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    GlassPillButton(title: "Espresso", isSelected: true) { }
                    GlassPillButton(title: "V60", isSelected: false) { }
                    GlassPillButton(title: "Aeropress", isSelected: false) { }
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
