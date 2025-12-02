import SwiftUI

/**
 A full-screen glass container with customizable material intensity.

 Use this container for modal sheets, full-screen overlays, or
 section backgrounds. Provides consistent glass morphism styling
 across the app.

 # Usage Examples

 ```swift
 GlassContainer {
     VStack {
         Text("Content")
     }
 }

 GlassContainer(material: .regular) {
     ScrollView {
         Text("Scrollable content")
     }
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct GlassContainer<Content: View>: View {

    /**
     Material intensity for background blur.
     */
    let material: Material

    /**
     Whether to apply safe area insets.
     */
    let ignoresSafeArea: Bool

    /**
     Container content builder.
     */
    let content: () -> Content

    /**
     Creates a glass container.

     - Parameters:
       - material: Background material intensity (default: .ultraThin)
       - ignoresSafeArea: Whether to extend into safe area (default: false)
       - content: Container content builder
     */
    init(
        material: Material = .ultraThin,
        ignoresSafeArea: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.material = material
        self.ignoresSafeArea = ignoresSafeArea
        self.content = content
    }

    var body: some View {
        ZStack {
            Rectangle()
                .fill(material)
                .ignoresSafeArea(ignoresSafeArea ? .all : [])

            content()
        }
    }
}

/**
 A sectioned glass container with rounded corners.

 Perfect for card-like sections within scrollable views.
 */
struct GlassSection<Content: View>: View {
    let title: String?
    let material: Material
    let cornerRadius: CGFloat
    let content: () -> Content

    init(
        title: String? = nil,
        material: Material = .ultraThin,
        cornerRadius: CGFloat = 20,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.material = material
        self.cornerRadius = cornerRadius
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
            }

            content()
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
        .background {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(material)
                .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 8)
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
 A glass panel that slides in from the bottom.

 Perfect for bottom sheets and modal presentations.
 */
struct GlassBottomSheet<Content: View>: View {
    @Binding var isPresented: Bool
    let content: () -> Content

    @State private var offset: CGFloat = UIScreen.main.bounds.height

    init(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self._isPresented = isPresented
        self.content = content
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismiss()
                    }
                    .transition(.opacity)

                VStack(spacing: 0) {
                    dragHandle

                    content()
                        .padding(.bottom, 20)
                }
                .background {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.regularMaterial)
                }
                .overlay(alignment: .top) {
                    RoundedRectangle(cornerRadius: 24)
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
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .offset(y: offset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.height > 0 {
                                offset = value.translation.height
                            }
                        }
                        .onEnded { value in
                            if value.translation.height > 100 {
                                dismiss()
                            } else {
                                withAnimation(.spring(response: 0.3)) {
                                    offset = 0
                                }
                            }
                        }
                )
                .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.3), value: isPresented)
        .onChange(of: isPresented) { _, newValue in
            if newValue {
                offset = 0
            } else {
                offset = UIScreen.main.bounds.height
            }
        }
    }

    private var dragHandle: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(.secondary.opacity(0.5))
            .frame(width: 40, height: 5)
            .padding(.top, 12)
            .padding(.bottom, 8)
    }

    private func dismiss() {
        withAnimation(.spring(response: 0.3)) {
            isPresented = false
        }
    }
}

/**
 Glassmorphic navigation bar component.
 */
struct GlassNavigationBar<Content: View>: View {
    let title: String
    let content: () -> Content

    init(
        title: String,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.content = content
    }

    var body: some View {
        HStack {
            Text(title)
                .font(.largeTitle.bold())

            Spacer()

            content()
        }
        .padding()
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.2),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 1)
        }
    }
}

#Preview("Glass Container") {
    GlassContainer {
        VStack(spacing: 24) {
            Text("Glass Container")
                .font(.largeTitle.bold())

            Text("This container uses ultra-thin material for a subtle glass effect.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            GlassButton(title: "Action Button") { }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Glass Section") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 20) {
                GlassSection(title: "Recent Activity") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(0..<3) { _ in
                            HStack {
                                Image(systemName: "cup.and.saucer.fill")
                                    .foregroundStyle(.espresso)

                                VStack(alignment: .leading) {
                                    Text("New brew logged")
                                        .font(.subheadline.bold())
                                    Text("2 minutes ago")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                        }
                    }
                }

                GlassSection(title: "Statistics", material: .regular) {
                    HStack(spacing: 20) {
                        StatColumn(value: "24", label: "Brews")
                        StatColumn(value: "8", label: "Beans")
                        StatColumn(value: "3", label: "Roasters")
                    }
                }
            }
            .padding()
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Bottom Sheet") {
    struct BottomSheetPreview: View {
        @State private var showSheet = false

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                VStack {
                    GlassButton(title: "Show Bottom Sheet", icon: "arrow.up.circle.fill") {
                        showSheet = true
                    }
                }

                GlassBottomSheet(isPresented: $showSheet) {
                    VStack(spacing: 20) {
                        Text("Bottom Sheet")
                            .font(.title.bold())

                        Text("Swipe down to dismiss")
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        GlassButton(title: "Close") {
                            showSheet = false
                        }
                    }
                    .padding()
                }
            }
        }
    }

    return BottomSheetPreview()
        .preferredColorScheme(.dark)
}

private struct StatColumn: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.bold())
                .foregroundStyle(.espresso)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
