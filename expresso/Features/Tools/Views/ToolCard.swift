import SwiftUI

/**
 Tool card component for grid display.

 Displays a single tool with its photo, type, and key specs in a
 glass morphism card suitable for 2-column grid layouts.

 Features:
 - Photo or icon placeholder
 - Tool name and type
 - Two key specifications
 - Interactive tap handling
 - Glass morphism design

 Usage Example:

 ```swift
 ToolCard(tool: sampleTool) {
     print("Tool tapped")
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct ToolCard: View {

    /**
     Tool to display.
     */
    let tool: Tool

    /**
     Action to perform when tapped.
     */
    let onTap: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: handleTap) {
            VStack(alignment: .leading, spacing: 12) {
                toolImage

                VStack(alignment: .leading, spacing: 4) {
                    Text(tool.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(tool.type.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                if let specs = toolSpecs {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(specs.prefix(2), id: \.self) { spec in
                            Text(spec)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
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
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }

    /**
     Tool image or icon placeholder.
     */
    @ViewBuilder
    private var toolImage: some View {
        if let photoUrl = tool.photoUrl, !photoUrl.isEmpty {
            AsyncImage(url: URL(string: photoUrl)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 100)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                case .failure, .empty:
                    iconPlaceholder
                @unknown default:
                    iconPlaceholder
                }
            }
        } else {
            iconPlaceholder
        }
    }

    /**
     Icon placeholder when no photo available.
     */
    private var iconPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.crema.opacity(0.3))

            Image(systemName: tool.type.icon)
                .font(.system(size: 36))
                .foregroundStyle(.espresso)
        }
        .frame(height: 100)
    }

    /**
     Tool specifications based on type.
     */
    private var toolSpecs: [String]? {
        guard let notes = tool.notes, !notes.isEmpty else {
            return defaultSpecs
        }

        return [notes]
    }

    /**
     Default specs based on tool type.
     */
    private var defaultSpecs: [String]? {
        if let brand = tool.brand, let model = tool.model {
            return [brand, model]
        } else if let brand = tool.brand {
            return [brand]
        } else if let model = tool.model {
            return [model]
        }
        return nil
    }

    private func handleTap() {
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        #endif

        onTap()
    }
}

#Preview("Tool Cards Grid") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(Tool.sampleToolsForGrid) { tool in
                    ToolCard(tool: tool) {
                        print("Tapped: \(tool.displayName)")
                    }
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}

extension Tool {
    static let sampleToolsForGrid: [Tool] = [
        Tool(
            userId: UUID(),
            type: .espressoMachine,
            brand: "La Marzocco",
            model: "Linea Mini",
            notes: "Temp: 93°C • Pressure: 9 bar"
        ),
        Tool(
            userId: UUID(),
            type: .grinder,
            brand: "Niche",
            model: "Zero",
            notes: "Grind: 5.0 • RPM: 300"
        ),
        Tool(
            userId: UUID(),
            type: .scale,
            brand: "Acaia",
            model: "Lunar",
            notes: "Auto-tare • 0.1g precision"
        ),
        Tool(
            userId: UUID(),
            type: .tamper,
            brand: "Normcore",
            model: "V4",
            notes: "58.5mm • 30 lbs pressure"
        ),
        Tool(
            userId: UUID(),
            type: .other,
            brand: "Pesado",
            model: "WDT",
            notes: "Distribution tool"
        ),
        Tool(
            userId: UUID(),
            type: .tamper,
            brand: "Pullman",
            model: "BigStep",
            notes: "58mm precision tamper"
        )
    ]
}
