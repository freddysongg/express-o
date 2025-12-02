import SwiftUI

/**
 Individual roaster card component.
 
 Features:
 - Roaster logo/icon
 - Roaster name and location
 - Website/Instagram links (visual only for now)
 - Verification badge
 - Glass morphism styling
 
 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct RoasterCard: View {
    let roaster: Roaster
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Logo placeholder
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "building.2.fill")
                        .font(.title3)
                        .foregroundStyle(.espresso)
                }
                .overlay {
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.3), .white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(roaster.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        if roaster.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                    }

                    if let location = roaster.location {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.caption2)
                            Text(location)
                                .font(.subheadline)
                        }
                        .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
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
}

#Preview {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()
        
        VStack(spacing: 16) {
            RoasterCard(roaster: Roaster.sample) {}
            RoasterCard(roaster: Roaster.samples[1]) {}
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

