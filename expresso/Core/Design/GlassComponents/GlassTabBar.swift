import SwiftUI
import UIKit

/**
 Custom glass morphism tab bar component.
 
 A premium iOS tab bar with frosted glass background, animated icons,
 and smooth spring-based interactions. Designed to match the express-o
 coffee app's glass design system.
 
 # Usage Example
 
 ```swift
 @State private var selectedTab = 0
 
 ZStack {
     TabView(selection: $selectedTab) {
         HomeView().tag(0)
         BeansView().tag(1)
         ToolsView().tag(2)
     }
 
     VStack {
         Spacer()
         GlassTabBar(
             selectedTab: $selectedTab,
             tabs: [
                 GlassTabItem(icon: "cup.and.saucer", label: "Brews", tag: 0),
                 GlassTabItem(icon: "leaf", label: "Beans", tag: 1),
                 GlassTabItem(icon: "wrench.and.screwdriver", label: "Tools", tag: 2)
             ]
         )
     }
     .ignoresSafeArea(edges: .bottom)
 }
 ```
 
 Features:
 - Ultra-thin material frosted glass background
 - Gradient glass border on top edge
 - Icon + label vertical layout
 - Selected state: filled icon, espresso color, bold label
 - Unselected state: outline icon, secondary color, regular label
 - Spring animation on tap with haptic feedback
 - Safe area aware padding
 
 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct GlassTabBar: View {
    @Binding var selectedTab: Int
    let tabs: [GlassTabItem]
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                TabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab.tag,
                    namespace: namespace,
                    action: {
                        selectTab(tab.tag)
                    }
                )
            }
        }
        .padding(6)
        .background {
            Capsule()
                .fill(.regularMaterial)
                .shadow(
                    color: .black.opacity(0.2),
                    radius: 20,
                    x: 0,
                    y: 10
                )
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.5),
                            .white.opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 48) // Increased bottom padding
        .scaleEffect(0.8) // Lower scale as requested
        .animation(.snappy(duration: 0.3, extraBounce: 0.2), value: selectedTab)
    }

    private func selectTab(_ tag: Int) {
        guard selectedTab != tag else { return }

        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()

        withAnimation(.snappy(duration: 0.3, extraBounce: 0.2)) {
            selectedTab = tag
        }
    }
}

/**
 Individual tab bar button with icon and label.
 */
private struct TabBarButton: View {
    let tab: GlassTabItem
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            isPressed = true
            action()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }) {
            ZStack {
                if isSelected {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    .roastOrange,
                                    .espresso
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            Capsule()
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        .containerRelativeFrame(.horizontal) { width, _ in width * 0.3 }
                        .matchedGeometryEffect(id: "activeTab", in: namespace)
                }

                VStack(spacing: 4) {
                    Image(systemName: iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .symbolEffect(.bounce, value: isSelected)

                    if isSelected {
                        Text(tab.label)
                            .font(.system(size: 13, weight: .bold))
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
                .foregroundStyle(contentColor)
                .padding(.vertical, 12)
                .padding(.horizontal, 20)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(TabBarButtonStyle())
        .frame(height: 64)
    }

    private var iconName: String {
        isSelected ? "\(tab.icon).fill" : tab.icon
    }

    private var contentColor: Color {
        isSelected ? .white : .secondary
    }
}

/**
 Custom button style that only handles opacity on press.
 Scale animation is handled by the icon separately for more control.
 */
private struct TabBarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.glassEase, value: configuration.isPressed)
    }
}

/**
 Tab item model containing icon, label, and tag.
 */
struct GlassTabItem: Identifiable {
    let id = UUID()
    let icon: String
    let label: String
    let tag: Int

    /**
     Creates a new tab item.
     
     - Parameters:
       - icon: SF Symbol name (without .fill suffix)
       - label: Display text below icon
       - tag: Unique identifier for tab selection
     */
    init(icon: String, label: String, tag: Int) {
        self.icon = icon
        self.label = label
        self.tag = tag
    }
}

#Preview("Glass Tab Bar - Light") {
    struct PreviewContainer: View {
        @State private var selectedTab = 0

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                VStack {
                    Spacer()

                    Text("Selected Tab: \(selectedTab)")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .glassCard()

                    Spacer()
                }

                VStack {
                    Spacer()
                    GlassTabBar(
                        selectedTab: $selectedTab,
                        tabs: [
                            GlassTabItem(icon: "cup.and.saucer", label: "Brews", tag: 0),
                            GlassTabItem(icon: "leaf", label: "Beans", tag: 1),
                            GlassTabItem(icon: "wrench.and.screwdriver", label: "Tools", tag: 2)
                        ]
                    )
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    return PreviewContainer()
        .preferredColorScheme(.light)
}

#Preview("Glass Tab Bar - Dark") {
    struct PreviewContainer: View {
        @State private var selectedTab = 1

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                VStack {
                    Spacer()

                    Text("Selected Tab: \(selectedTab)")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .glassCard()

                    Spacer()
                }

                VStack {
                    Spacer()
                    GlassTabBar(
                        selectedTab: $selectedTab,
                        tabs: [
                            GlassTabItem(icon: "cup.and.saucer", label: "Brews", tag: 0),
                            GlassTabItem(icon: "leaf", label: "Beans", tag: 1),
                            GlassTabItem(icon: "wrench.and.screwdriver", label: "Tools", tag: 2)
                        ]
                    )
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    return PreviewContainer()
        .preferredColorScheme(.dark)
}

#Preview("Glass Tab Bar - All States") {
    struct PreviewContainer: View {
        @State private var selectedTab = 0

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                VStack {
                    Spacer()
                    GlassTabBar(
                        selectedTab: $selectedTab,
                        tabs: [
                            GlassTabItem(icon: "cup.and.saucer", label: "Brews", tag: 0),
                            GlassTabItem(icon: "leaf", label: "Beans", tag: 1),
                            GlassTabItem(icon: "building.2", label: "Roasters", tag: 2),
                            GlassTabItem(icon: "wrench.and.screwdriver", label: "Tools", tag: 3)
                        ]
                    )
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    return PreviewContainer()
        .preferredColorScheme(.dark)
}
