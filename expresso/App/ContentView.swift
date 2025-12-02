import SwiftUI

/**
 Root view of the express-o application.

 Demonstrates glass UI components with a custom glass morphism tab bar.
 This view serves as both the main interface and a showcase of the
 custom glass morphism design system.

 Features:
 - Custom glass tab bar with frosted background
 - Glass UI component demonstrations
 - Coffee-themed color palette
 - Adaptive layout for different screen sizes
 - Smooth spring-based tab animations
 */
struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            BrewsHomeView()
                .tag(0)
            
            BeansLibraryView()
                .tag(1)
            
            RoastersView()
                .tag(2)
            
            ToolsView()
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .safeAreaInset(edge: .bottom) {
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
    }
}

/**
 Home view for the Brews tab.

 Features hero image, brew list with filter, and clean navigation.
 */
struct BrewsHomeView: View {
    @State private var showingNewBrew = false
    @State private var showingFilter = false
    @State private var showingProfile = false
    @State private var viewModel = BrewsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Fixed Hero Background
                GeometryReader { geometry in
                    HeroImageCard(
                        imageName: "espresso-machine-hero",
                        height: geometry.size.height * 0.65
                    )
                }
                .ignoresSafeArea()
                
                // Profile Button (Top Right of Hero)
                HStack {
                    Spacer()
                    GlassCircleButton(icon: "person.crop.circle", size: 44) {
                        showingProfile = true
                    }
                    .padding(.top, 60) // Adjust for safe area
                    .padding(.trailing, 20)
                }
                .zIndex(1)
                
                // Content
                ScrollView {
                    VStack(spacing: 0) {
                        // Transparent spacer to reveal hero
                        Color.clear
                            .frame(height: UIScreen.main.bounds.height * 0.55)
                        
                        // Content Section
                        VStack(spacing: 20) {
                            brewListSection
                                .padding(.top, 0)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 24)
                        .background {
                            Rectangle()
                                .fill(.ultraThinMaterial)
                                .mask(
                                    VStack(spacing: 0) {
                                        LinearGradient(
                                            colors: [.black, .black],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        .frame(height: 60)
                                        
                                        Rectangle()
                                    }
                                )
                        }
                        .background(
                            Color.coffeeBrown.gradient
                                .opacity(0.95)
                        )
                        .clipShape(RoundedCorner(radius: 32, corners: [.topLeft, .topRight]))
                    }
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("")
            .sheet(isPresented: $showingNewBrew) {
                NewBrewSheet()
            }
            .sheet(isPresented: $showingFilter) {
                FilterBrewsModal(
                    onApply: { filters in
                        print("Applied filters: \(filters)")
                    },
                    onReset: {
                        print("Reset filters")
                    }
                )
            }
            .task {
                await viewModel.fetchBrews()
            }
        }
    }

    /**
     Brew list section with header and filter button.
     */
    private var brewListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                Text("Brews")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.primary)
                    .padding(.leading, 4)

                Spacer()

                HStack(spacing: 8) {
                    GlassCircleButton(icon: "line.3.horizontal.decrease.circle", size: 44, iconScale: 1.4) {
                        showingFilter = true
                    }
                    
                    GlassCircleButton(icon: "plus", size: 44) {
                        showingNewBrew = true
                    }
                }
            }
            .padding(.top, -8)

            LazyVStack(spacing: 12) {
                if viewModel.isLoading && viewModel.brews.isEmpty {
                    ProgressView()
                        .padding()
                } else if viewModel.brews.isEmpty {
                     Text("No brews yet")
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    ForEach(viewModel.brews) { brew in
                        BrewListCard(
                            title: brew.method,
                            beanName: "Unknown Bean", // Placeholder until relationships are fetched
                            roasterName: "Unknown Roaster", // Placeholder
                            date: brew.createdAt.formatted(.dateTime.month().day()),
                            time: brew.createdAt.formatted(.dateTime.hour().minute()),
                            weight: "\(Int(brew.doseGrams ?? 0))g",
                            ratio: brew.brewRatio.map { String(format: "1:%.1f", $0) } ?? "-"
                        ) {
                            print("Navigate to brew \(brew.id)")
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
        }
    }
}

/**
 New brew creation sheet.
 */
struct NewBrewSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            GlassContainer {
                VStack(spacing: 24) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.espresso)

                    Text("New Brew Log")
                        .font(.title.bold())

                    Text("Coming soon: Full brew logging interface with extraction tracking, grind settings, and taste notes.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
            }
            .navigationTitle("New Brew")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

/**
 Beans library view organized by roasters with collapsible groups.
 */
struct BeansLibraryView: View {
    @State private var searchText = ""
    @State private var showingAddBean = false
    @State private var showingAddRoaster = false
    @State private var expandedRoasters: Set<UUID> = []

    @State private var roasters: [Roaster] = Roaster.samples
    @State private var beans: [Bean] = []

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        headerSection
                        
                        searchBar
                            .padding(.horizontal, 12)

                        VStack(spacing: 12) {
                            ForEach(groupedBeans, id: \.roaster.id) { group in
                                RoasterGroup(
                                    roaster: group.roaster,
                                    beans: group.beans,
                                    isExpanded: Binding(
                                        get: { expandedRoasters.contains(group.roaster.id) },
                                        set: { isExpanded in
                                            if isExpanded {
                                                expandedRoasters.insert(group.roaster.id)
                                            } else {
                                                expandedRoasters.remove(group.roaster.id)
                                            }
                                        }
                                    ),
                                    onBeanTap: { bean in
                                        print("Bean tapped: \(bean.name)")
                                    }
                                )
                            }

                            addNewBeanButton
                        }
                        .padding(.horizontal, 12)

                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GlassCircleButton(icon: "plus", size: 44) {
                        showingAddBean = true
                    }
                }
            }
            .sheet(isPresented: $showingAddBean) {
                AddBeanModalSimple(roasters: roasters) { bean in
                    beans.append(bean)
                }
            }
            .onAppear {
                loadSampleData()
            }
        }
    }

    private var headerSection: some View {
        HStack {
            Text("Beans")
                .font(.largeTitle.bold())
                .padding(.leading, 2)
            
            Spacer()
        }
        .padding(.top, 8)
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField("Search beans...", text: $searchText)
                    .foregroundStyle(.primary)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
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
    }

    private var addNewBeanButton: some View {
        Button(action: { showingAddBean = true }) {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.title3)
                    .foregroundStyle(.espresso)

                Text("Add New Bean")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 2, dash: [8, 4])
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                .espresso.opacity(0.5),
                                .espresso.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial.opacity(0.5))
            }
        }
        .buttonStyle(.plain)
    }

    private struct RoasterBeanGroup {
        let roaster: Roaster
        let beans: [Bean]
    }

    private var groupedBeans: [RoasterBeanGroup] {
        let filtered = searchText.isEmpty ? beans : beans.filter { bean in
            bean.name.localizedCaseInsensitiveContains(searchText) ||
            bean.origin?.localizedCaseInsensitiveContains(searchText) ?? false ||
            bean.flavorNotes.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }

        var groups: [UUID: [Bean]] = [:]
        for bean in filtered {
            if let roasterId = bean.roasterId {
                groups[roasterId, default: []].append(bean)
            }
        }

        return groups.compactMap { roasterId, beans in
            guard let roaster = roasters.first(where: { $0.id == roasterId }) else {
                return nil
            }
            return RoasterBeanGroup(roaster: roaster, beans: beans.sorted { $0.name < $1.name })
        }
        .sorted { $0.roaster.name < $1.roaster.name }
    }

    private func loadSampleData() {
        let blueBottle = roasters[0]
        let intelligentsia = roasters[2]
        let counterCulture = roasters[3]

        beans = [
            Bean(
                userId: UUID(),
                roasterId: blueBottle.id,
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
                roasterId: blueBottle.id,
                name: "Giant Steps",
                origin: "Blend",
                roastLevel: "Medium",
                roastDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()),
                flavorNotes: ["Chocolate", "Hazelnut", "Caramel"],
                processMethod: "Mixed"
            ),
            Bean(
                userId: UUID(),
                roasterId: intelligentsia.id,
                name: "Guatemala Antigua",
                origin: "Guatemala",
                roastLevel: "Medium",
                roastDate: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
                flavorNotes: ["Cocoa", "Brown Sugar", "Orange"],
                processMethod: "Washed",
                elevationMeters: 1500
            ),
            Bean(
                userId: UUID(),
                roasterId: counterCulture.id,
                name: "Brazil Yellow Bourbon",
                origin: "Brazil",
                roastLevel: "Medium",
                roastDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()),
                flavorNotes: ["Peanut", "Dark Chocolate", "Caramel"],
                processMethod: "Natural",
                elevationMeters: 1200
            )
        ]

        expandedRoasters.insert(counterCulture.id)
    }
}

/**
 Placeholder view for Roasters tab.
 */
struct RoastersView: View {
    @State private var searchText = ""
    @State private var showingAddRoaster = false
    @State private var roasters: [Roaster] = Roaster.samples

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                        
                        // Search
                        searchBar
                            .padding(.horizontal, 12)
                        
                        // List
                        VStack(spacing: 12) {
                            ForEach(filteredRoasters) { roaster in
                                RoasterCard(roaster: roaster) {
                                    print("Roaster tapped: \(roaster.name)")
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GlassCircleButton(icon: "plus", size: 44) {
                        showingAddRoaster = true
                    }
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            Text("Roasters")
                .font(.largeTitle.bold())
                .padding(.leading, 2)
            
            Spacer()
        }
        .padding(.top, 8)
    }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField("Search roasters...", text: $searchText)
                    .foregroundStyle(.primary)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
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
    }
    
    private var filteredRoasters: [Roaster] {
        if searchText.isEmpty {
            return roasters
        }
        return roasters.filter { roaster in
            roaster.name.localizedCaseInsensitiveContains(searchText) ||
            (roaster.location?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }
}

/**
 Tools view showing brewing equipment in a grid layout.

 Displays the user's collection of brewing tools with glass morphism
 cards in a 2-column grid. Features add and edit functionality.
 */
struct ToolsView: View {
    @State private var tools: [Tool] = Tool.sampleToolsForGrid
    @State private var showingAddTool = false
    @State private var selectedTool: Tool?
    @State private var showingEditTool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        headerSection
                        
                        if tools.isEmpty {
                            emptyState
                                .padding(.horizontal, 12)
                        } else {
                            toolsGrid
                                .padding(.horizontal, 12)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GlassCircleButton(icon: "plus", size: 44) {
                        showingAddTool = true
                    }
                }
            }
            .sheet(isPresented: $showingAddTool) {
                AddToolModal { newTool in
                    withAnimation(.glassSpring) {
                        tools.append(newTool)
                    }
                }
            }
            .sheet(isPresented: $showingEditTool) {
                if let tool = selectedTool {
                    EditToolModal(
                        tool: tool,
                        onSave: { updatedTool in
                            if let index = tools.firstIndex(where: { $0.id == updatedTool.id }) {
                                withAnimation(.glassSpring) {
                                    tools[index] = updatedTool
                                }
                            }
                        },
                        onDelete: { toolToDelete in
                            if let index = tools.firstIndex(where: { $0.id == toolToDelete.id }) {
                                _ = withAnimation(.glassSpring) {
                                    tools.remove(at: index)
                                }
                            }
                        }
                    )
                }
            }
        }
    }

    private var headerSection: some View {
        HStack {
            Text("Tools")
                .font(.largeTitle.bold())
                .padding(.leading, 2)
            
            Spacer()
        }
        .padding(.top, 8)
    }

    /**
     Empty state view when no tools exist.
     */
    private var emptyState: some View {
        VStack(spacing: 24) {
            GlassCard(padding: 32) {
                VStack(spacing: 20) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.espresso)

                    VStack(spacing: 8) {
                        Text("No Tools Yet")
                            .font(.title2.bold())

                        Text("Add your first brewing tool to get started")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .padding()

            GlassButton(
                title: "Add First Tool",
                icon: "plus.circle.fill",
                style: .primary
            ) {
                showingAddTool = true
            }
            .padding(.horizontal)
        }
    }

    /**
     Grid layout of tools.
     */
    private var toolsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            ForEach(Array(tools.enumerated()), id: \.element.id) { index, tool in
                ToolCard(tool: tool) {
                    selectedTool = tool
                    showingEditTool = true
                }
                .glassAppear(delay: Double(index) * 0.05)
            }
        }
        .padding(.bottom, 0)
    }
}

#Preview("Light Mode") {
    ContentView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ContentView()
        .preferredColorScheme(.dark)
}
