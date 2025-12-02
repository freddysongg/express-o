import SwiftUI

/**
 Individual bean card component displaying bean details within a roaster group.

 Features:
 - Bean name and roast level
 - Roaster name
 - Origin with flag emoji
 - Roast date
 - Flavor notes (comma-separated)
 - Growing details (altitude, process, variety)
 - Glass morphism styling
 - Tap to view details

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct BeanCard: View {
    let bean: Bean
    let roasterName: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 8) {
                    Text(bean.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    if let roastLevel = bean.roastLevel {
                        Text(roastLevel)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            }
                    }
                }

                Text(roasterName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 4) {
                    if let origin = bean.origin {
                        Text(countryFlag(for: origin))
                            .font(.caption)

                        Text(origin)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if bean.origin != nil && bean.roastDate != nil {
                        Text("•")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if let roastDate = bean.roastDate {
                        Text(formatDate(roastDate))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if !bean.flavorNotes.isEmpty {
                    Text(bean.flavorNotes.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 12) {
                    if let elevation = bean.elevationMeters {
                        Label(formatElevation(elevation), systemImage: "mountain.2")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if let process = bean.processMethod {
                        Text(process)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if let variety = bean.origin, variety.contains("Yellow Bourbon") {
                        Text("Yellow Bourbon")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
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
    }

    private func countryFlag(for origin: String) -> String {
        let countryFlags: [String: String] = [
            "Ethiopia": "🇪🇹",
            "Brazil": "🇧🇷",
            "Colombia": "🇨🇴",
            "Kenya": "🇰🇪",
            "Guatemala": "🇬🇹",
            "Costa Rica": "🇨🇷",
            "Blend": "🌍"
        ]
        return countryFlags[origin] ?? "🌍"
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter.string(from: date)
    }

    private func formatElevation(_ meters: Int) -> String {
        if meters >= 1000 {
            let lower = (meters / 100) * 100
            let upper = lower + 200
            return "\(lower)-\(upper)m"
        }
        return "\(meters)m"
    }
}

#Preview("Bean Card") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack(spacing: 16) {
            BeanCard(
                bean: Bean(
                    userId: UUID(),
                    name: "Brazil Yellow Bourbon",
                    origin: "Brazil",
                    roastLevel: "Medium",
                    roastDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()),
                    flavorNotes: ["Peanut", "Dark Chocolate", "Caramel"],
                    processMethod: "Natural",
                    elevationMeters: 1200
                ),
                roasterName: "Counter Culture"
            ) {
                print("Bean tapped")
            }

            BeanCard(
                bean: Bean(
                    userId: UUID(),
                    name: "Ethiopian Yirgacheffe",
                    origin: "Ethiopia",
                    roastLevel: "Light",
                    roastDate: Calendar.current.date(byAdding: .day, value: -3, to: Date()),
                    flavorNotes: ["Bergamot", "Jasmine", "Lemon"],
                    processMethod: "Washed",
                    elevationMeters: 2000
                ),
                roasterName: "Blue Bottle"
            ) {
                print("Bean tapped")
            }

            BeanCard(
                bean: Bean(
                    userId: UUID(),
                    name: "Giant Steps",
                    origin: "Blend",
                    roastLevel: "Medium",
                    roastDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()),
                    flavorNotes: ["Chocolate", "Hazelnut", "Caramel"],
                    processMethod: "Mixed"
                ),
                roasterName: "Blue Bottle"
            ) {
                print("Bean tapped")
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
