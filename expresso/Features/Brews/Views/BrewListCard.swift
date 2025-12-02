import SwiftUI

/**
 Brew list card component with glass morphism design.

 Displays a brew entry with title, bean/roaster info, and metadata badges.
 Designed for the home screen brew list with tap navigation to detail view.

 Features:
 - Glass card with interactive states
 - Title and subtitle hierarchy
 - Metadata badges (date, time, weight, ratio)
 - Chevron indicator for navigation
 - Smooth tap animations

 # Usage Example

 ```swift
 BrewListCard(
     title: "Morning Espresso",
     beanName: "Ethiopian Yirgacheffe",
     roasterName: "Blue Bottle",
     date: "Nov 28",
     time: "7:42 AM",
     weight: "18g",
     ratio: "1:2.2"
 ) {
     // Navigate to detail view
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct BrewListCard: View {

    /**
     Brew title (e.g., "Morning Espresso").
     */
    let title: String

    /**
     Coffee bean name.
     */
    let beanName: String

    /**
     Roaster name.
     */
    let roasterName: String

    /**
     Brew date (e.g., "Nov 28").
     */
    let date: String

    /**
     Brew time (e.g., "7:42 AM").
     */
    let time: String

    /**
     Coffee weight (e.g., "18g").
     */
    let weight: String

    /**
     Brew ratio (e.g., "1:2.2").
     */
    let ratio: String

    /**
     Tap action for navigation.
     */
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: handleTap) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)

                    HStack(spacing: 6) {
                        Text(beanName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Circle()
                            .fill(.secondary.opacity(0.5))
                            .frame(width: 3, height: 3)

                        Text(roasterName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    metadataRow
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .shadow(
                        color: .black.opacity(isPressed ? 0.05 : 0.1),
                        radius: isPressed ? 5 : 10,
                        x: 0,
                        y: isPressed ? 2 : 5
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16)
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
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(beanName) by \(roasterName)")
        .accessibilityHint("Double tap to view details")
        .accessibilityAddTraits(.isButton)
    }

    /**
     Metadata row with icons and values.
     */
    private var metadataRow: some View {
        HStack(spacing: 12) {
            MetadataBadge(icon: "calendar", value: date)
            MetadataBadge(icon: "clock", value: time)
            MetadataBadge(icon: "scalemass", value: weight)
            MetadataBadge(icon: "drop", value: ratio)
        }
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
 Individual metadata badge with icon and value.
 */
private struct MetadataBadge: View {
    let icon: String
    let value: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.espresso)

            Text(value)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("Brew List Cards") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 12) {
                BrewListCard(
                    title: "Morning Espresso",
                    beanName: "Ethiopian Yirgacheffe",
                    roasterName: "Blue Bottle",
                    date: "Nov 28",
                    time: "7:42 AM",
                    weight: "18g",
                    ratio: "1:2.2"
                ) {
                    print("Tapped Morning Espresso")
                }

                BrewListCard(
                    title: "Afternoon Cortado",
                    beanName: "Guatemala Antigua",
                    roasterName: "Intelligentsia",
                    date: "Nov 28",
                    time: "2:15 PM",
                    weight: "18g",
                    ratio: "1:2.5"
                ) {
                    print("Tapped Afternoon Cortado")
                }

                BrewListCard(
                    title: "Classic Americano",
                    beanName: "Colombia Supremo",
                    roasterName: "Stumptown",
                    date: "Nov 27",
                    time: "8:30 AM",
                    weight: "20g",
                    ratio: "1:2.0"
                ) {
                    print("Tapped Classic Americano")
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack {
            BrewListCard(
                title: "Morning Espresso",
                beanName: "Ethiopian Yirgacheffe",
                roasterName: "Blue Bottle",
                date: "Nov 28",
                time: "7:42 AM",
                weight: "18g",
                ratio: "1:2.2"
            ) {
                print("Tapped")
            }
            .padding()

            Spacer()
        }
    }
    .preferredColorScheme(.light)
}
