import SwiftUI

/**
 Color extensions for the express-o coffee theme.

 Provides semantic color names aligned with coffee and espresso
 aesthetics, supporting both light and dark modes.

 # Usage Example

 ```swift
 Text("Title")
     .foregroundStyle(.espresso)

 Rectangle()
     .fill(.coffeeBrown.gradient)

 Circle()
     .stroke(.crema, lineWidth: 2)
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
extension Color {

    /**
     Primary espresso brown color.

     Dark, rich brown reminiscent of espresso crema.
     - Light mode: Deep brown
     - Dark mode: Warm brown with higher luminance
     */
    static let espresso = Color(
        light: Color(red: 0.29, green: 0.16, blue: 0.08),
        dark: Color(red: 0.8, green: 0.6, blue: 0.4)
    )

    /**
     Coffee brown background color.

     Warm medium brown for backgrounds and cards.
     - Light mode: Light coffee brown
     - Dark mode: Dark coffee brown
     */
    static let coffeeBrown = Color(
        light: Color(red: 0.45, green: 0.35, blue: 0.25),
        dark: Color(red: 0.15, green: 0.12, blue: 0.10)
    )

    /**
     Crema beige accent color.

     Light beige inspired by espresso crema.
     - Light mode: Warm beige
     - Dark mode: Muted beige
     */
    static let crema = Color(
        light: Color(red: 0.95, green: 0.90, blue: 0.80),
        dark: Color(red: 0.70, green: 0.60, blue: 0.50)
    )

    /**
     Roasted coffee dark brown.

     Very dark brown for text and high contrast elements.
     - Light mode: Almost black
     - Dark mode: Light brown for readability
     */
    static let roasted = Color(
        light: Color(red: 0.15, green: 0.10, blue: 0.05),
        dark: Color(red: 0.90, green: 0.85, blue: 0.80)
    )

    /**
     Latte cream color.

     Soft cream color for highlights and accents.
     - Light mode: Pure cream
     - Dark mode: Muted cream
     */
    static let latte = Color(
        light: Color(red: 0.98, green: 0.96, blue: 0.92),
        dark: Color(red: 0.60, green: 0.55, blue: 0.50)
    )

    /**
     Arabica green accent.

     Fresh green inspired by coffee beans.
     - Light mode: Muted green
     - Dark mode: Vibrant green
     */
    static let arabica = Color(
        light: Color(red: 0.40, green: 0.60, blue: 0.40),
        dark: Color(red: 0.50, green: 0.80, blue: 0.50)
    )

    /**
     Roast orange accent.

     Warm orange reminiscent of coffee roasting.
     - Light mode: Deep orange
     - Dark mode: Bright orange
     */
    static let roastOrange = Color(
        light: Color(red: 0.85, green: 0.45, blue: 0.20),
        dark: Color(red: 0.95, green: 0.65, blue: 0.40)
    )

    /**
     Steam white accent.

     Clean white with slight warmth.
     - Light mode: Off-white
     - Dark mode: Warm gray
     */
    static let steam = Color(
        light: Color(red: 0.95, green: 0.95, blue: 0.93),
        dark: Color(red: 0.25, green: 0.25, blue: 0.23)
    )
}

/**
 Helper initializer for adaptive colors.
 */
extension Color {
    init(light: Color, dark: Color) {
        self.init(UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(dark)
            default:
                return UIColor(light)
            }
        })
    }
}

/**
 ShapeStyle extension to make colors accessible with dot notation.

 This allows using `.espresso` instead of `Color.espresso` in foregroundStyle and other ShapeStyle contexts.
 */
extension ShapeStyle where Self == Color {

    /// Primary espresso brown color
    static var espresso: Color { Color.espresso }

    /// Coffee brown background color
    static var coffeeBrown: Color { Color.coffeeBrown }

    /// Crema beige accent color
    static var crema: Color { Color.crema }

    /// Roasted coffee dark brown
    static var roasted: Color { Color.roasted }

    /// Latte cream color
    static var latte: Color { Color.latte }

    /// Arabica green accent
    static var arabica: Color { Color.arabica }

    /// Roast orange accent
    static var roastOrange: Color { Color.roastOrange }

    /// Steam white accent
    static var steam: Color { Color.steam }
}

/**
 Gradient presets for coffee-themed backgrounds.
 */
extension LinearGradient {

    /**
     Espresso gradient from dark to medium brown.
     */
    static let espressoGradient = LinearGradient(
        colors: [
            Color.espresso,
            Color.coffeeBrown
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /**
     Latte gradient from cream to light brown.
     */
    static let latteGradient = LinearGradient(
        colors: [
            Color.latte,
            Color.crema
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /**
     Coffee gradient with multiple stops.
     */
    static let coffeeGradient = LinearGradient(
        colors: [
            Color.roasted,
            Color.espresso,
            Color.coffeeBrown
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /**
     Sunrise gradient with warm tones.
     */
    static let sunriseGradient = LinearGradient(
        colors: [
            Color.roastOrange,
            Color.espresso,
            Color.coffeeBrown
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /**
     Glass overlay gradient for glassmorphism effects.
     */
    static let glassOverlay = LinearGradient(
        colors: [
            Color.white.opacity(0.3),
            Color.white.opacity(0.1)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/**
 Radial gradient presets.
 */
extension RadialGradient {

    /**
     Spotlight effect gradient.
     */
    static let spotlight = RadialGradient(
        colors: [
            Color.latte.opacity(0.6),
            Color.coffeeBrown.opacity(0.2),
            Color.clear
        ],
        center: .topLeading,
        startRadius: 0,
        endRadius: 400
    )

    /**
     Coffee bean gradient.
     */
    static let coffeeBean = RadialGradient(
        colors: [
            Color.roastOrange,
            Color.espresso,
            Color.roasted
        ],
        center: .center,
        startRadius: 20,
        endRadius: 100
    )
}

/**
 Angular gradient presets for circular elements.
 */
extension AngularGradient {

    /**
     Rainbow coffee gradient.
     */
    static let coffeeRainbow = AngularGradient(
        colors: [
            Color.roastOrange,
            Color.espresso,
            Color.arabica,
            Color.coffeeBrown,
            Color.roastOrange
        ],
        center: .center
    )
}

#Preview("Color Palette") {
    ScrollView {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Primary Colors")
                    .font(.title2.bold())
                    .padding(.horizontal)

                ColorSwatch(name: "Espresso", color: .espresso)
                ColorSwatch(name: "Coffee Brown", color: .coffeeBrown)
                ColorSwatch(name: "Roasted", color: .roasted)
            }

            VStack(alignment: .leading, spacing: 16) {
                Text("Accent Colors")
                    .font(.title2.bold())
                    .padding(.horizontal)

                ColorSwatch(name: "Crema", color: .crema)
                ColorSwatch(name: "Latte", color: .latte)
                ColorSwatch(name: "Steam", color: .steam)
            }

            VStack(alignment: .leading, spacing: 16) {
                Text("Highlight Colors")
                    .font(.title2.bold())
                    .padding(.horizontal)

                ColorSwatch(name: "Arabica Green", color: .arabica)
                ColorSwatch(name: "Roast Orange", color: .roastOrange)
            }

            VStack(alignment: .leading, spacing: 16) {
                Text("Gradients")
                    .font(.title2.bold())
                    .padding(.horizontal)

                GradientSwatch(name: "Espresso", gradient: .espressoGradient)
                GradientSwatch(name: "Latte", gradient: .latteGradient)
                GradientSwatch(name: "Coffee", gradient: .coffeeGradient)
                GradientSwatch(name: "Sunrise", gradient: .sunriseGradient)
            }
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}

#Preview("Dark Mode") {
    ScrollView {
        VStack(spacing: 16) {
            ColorSwatch(name: "Espresso", color: .espresso)
            ColorSwatch(name: "Coffee Brown", color: .coffeeBrown)
            ColorSwatch(name: "Crema", color: .crema)
            ColorSwatch(name: "Roasted", color: .roasted)

            GradientSwatch(name: "Espresso Gradient", gradient: .espressoGradient)
            GradientSwatch(name: "Coffee Gradient", gradient: .coffeeGradient)
        }
        .padding()
    }
    .background(Color.coffeeBrown)
    .preferredColorScheme(.dark)
}

/**
 Preview helper for color swatches.
 */
private struct ColorSwatch: View {
    let name: String
    let color: Color

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(width: 60, height: 60)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(.secondary.opacity(0.3), lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)

                Text("Color")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal)
    }
}

/**
 Preview helper for gradient swatches.
 */
private struct GradientSwatch: View {
    let name: String
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.headline)
                .padding(.horizontal)

            RoundedRectangle(cornerRadius: 12)
                .fill(gradient)
                .frame(height: 80)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(.secondary.opacity(0.3), lineWidth: 1)
                }
                .padding(.horizontal)
        }
    }
}
