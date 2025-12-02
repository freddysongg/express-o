import SwiftUI

/**
 Collapsible roaster group component for organizing beans by roaster.

 Features:
 - Roaster name with coffee cup icon
 - Bean count badge
 - Expandable/collapsible animation
 - List of bean cards when expanded
 - Smooth transitions
 - Glass morphism styling

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct RoasterGroup: View {
    let roaster: Roaster
    let beans: [Bean]
    @Binding var isExpanded: Bool
    let onBeanTap: (Bean) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: {
                withAnimation(.glassSpring) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.title3)
                        .foregroundStyle(.espresso)

                    Text(roaster.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("(\(beans.count))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.2),
                                    .white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 12) {
                    ForEach(beans) { bean in
                        BeanCard(
                            bean: bean,
                            roasterName: roaster.name,
                            onTap: { onBeanTap(bean) }
                        )
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity
                        ))
                    }
                }
                .padding(.leading, 8)
            }
        }
    }
}

#Preview("Roaster Group - Collapsed") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 16) {
                RoasterGroup(
                    roaster: Roaster(
                        name: "Blue Bottle",
                        location: "Oakland, CA"
                    ),
                    beans: [
                        Bean(
                            userId: UUID(),
                            name: "Ethiopian Yirgacheffe",
                            origin: "Ethiopia",
                            roastLevel: "Light"
                        ),
                        Bean(
                            userId: UUID(),
                            name: "Giant Steps",
                            origin: "Blend",
                            roastLevel: "Medium"
                        )
                    ],
                    isExpanded: .constant(false),
                    onBeanTap: { _ in }
                )

                RoasterGroup(
                    roaster: Roaster(
                        name: "Intelligentsia",
                        location: "Chicago, IL"
                    ),
                    beans: [
                        Bean(
                            userId: UUID(),
                            name: "Guatemala Antigua",
                            origin: "Guatemala",
                            roastLevel: "Medium"
                        )
                    ],
                    isExpanded: .constant(false),
                    onBeanTap: { _ in }
                )
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Roaster Group - Expanded") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 16) {
                RoasterGroup(
                    roaster: Roaster(
                        name: "Blue Bottle",
                        location: "Oakland, CA"
                    ),
                    beans: [
                        Bean(
                            userId: UUID(),
                            name: "Ethiopian Yirgacheffe",
                            origin: "Ethiopia",
                            roastLevel: "Light",
                            roastDate: Calendar.current.date(byAdding: .day, value: -3, to: Date()),
                            flavorNotes: ["Bergamot", "Jasmine", "Lemon"],
                            processMethod: "Washed",
                            elevationMeters: 2000
                        ),
                        Bean(
                            userId: UUID(),
                            name: "Giant Steps",
                            origin: "Blend",
                            roastLevel: "Medium",
                            roastDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()),
                            flavorNotes: ["Chocolate", "Hazelnut", "Caramel"],
                            processMethod: "Mixed"
                        )
                    ],
                    isExpanded: .constant(true),
                    onBeanTap: { _ in }
                )

                RoasterGroup(
                    roaster: Roaster(
                        name: "Counter Culture",
                        location: "Durham, NC"
                    ),
                    beans: [
                        Bean(
                            userId: UUID(),
                            name: "Brazil Yellow Bourbon",
                            origin: "Brazil",
                            roastLevel: "Medium",
                            roastDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()),
                            flavorNotes: ["Peanut", "Dark Chocolate", "Caramel"],
                            processMethod: "Natural",
                            elevationMeters: 1200
                        )
                    ],
                    isExpanded: .constant(true),
                    onBeanTap: { _ in }
                )
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}
