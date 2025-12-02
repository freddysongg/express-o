import SwiftUI

/**
 Hero image card with glass morphism overlay.
 
 A beautiful hero component that displays a prominent coffee photo with glass effects.
 Perfect for home screen headers.
 
 Features:
 - Large hero image with placeholder support
 - Subtle glass overlay with edge fade
 - Smooth fade-in animation on appear
 - Rounded corners with glass border
 - Responsive layout
 
 # Usage Example
 
 ```swift
 HeroImageCard(
     imageName: "hero-espresso"
 )
 ```
 
 For placeholder during development:
 ```swift
 HeroImageCard(
     imageName: nil
 )
 ```
 
 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct HeroImageCard: View {

    /**
     Optional image name from asset catalog.
     If nil, shows a beautiful gradient placeholder.
     */
    let imageName: String?

    /**
     Hero card height.
     */
    let height: CGFloat

    /**
     Corner radius for the card.
     */
    let cornerRadius: CGFloat

    /**
     Initializes the hero image card.
     
     - Parameters:
       - imageName: Optional asset name for hero image
       - height: Card height (default: 360)
       - cornerRadius: Corner radius (default: 24)
     */
    init(
        imageName: String? = nil,
        height: CGFloat = 360,
        cornerRadius: CGFloat = 24
    ) {
        self.imageName = imageName
        self.height = height
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            heroImageLayer

            glassOverlayLayer
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay {
            glassBorder
        }
        .glassAppear(delay: 0.1)
    }

    /**
     Hero image or gradient placeholder.
     */
    private var heroImageLayer: some View {
        Group {
            if let imageName {
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                placeholderGradient
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /**
     Beautiful gradient placeholder when no image is provided.
     */
    private var placeholderGradient: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.roasted.opacity(0.9),
                    Color.espresso,
                    Color.coffeeBrown
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.latte.opacity(0.4),
                                Color.crema.opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
            }
        }
    }

    /**
     Glass overlay with subtle blur at edges.
     Creates depth and makes badges more readable.
     */
    private var glassOverlayLayer: some View {
        VStack(spacing: 0) {
            Spacer()

            LinearGradient(
                colors: [
                    Color.clear,
                    Color.black.opacity(0.15),
                    Color.black.opacity(0.35)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: height * 0.4)
        }
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.1)
        }
    }

    /**
     Glass border with gradient.
     */
    private var glassBorder: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.3),
                        Color.white.opacity(0.1),
                        Color.white.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
    }
}

#Preview("Hero with Placeholder") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        VStack {
            HeroImageCard(
                imageName: nil
            )
            .padding()

            Spacer()
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Hero Variations") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Default Size")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    HeroImageCard(
                        imageName: nil
                    )
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Compact")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    HeroImageCard(
                        imageName: nil,
                        height: 280
                    )
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Large")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    HeroImageCard(
                        imageName: nil,
                        height: 420
                    )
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
            HeroImageCard(
                imageName: nil
            )
            .padding()

            Spacer()
        }
    }
    .preferredColorScheme(.light)
}
