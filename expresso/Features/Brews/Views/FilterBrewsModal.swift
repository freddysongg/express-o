import SwiftUI

/**
 Filter and sort modal for brew list.

 Provides filtering and sorting options for the brew list with a clean
 glass morphism interface. Includes date range, beverage type, bean origin,
 rating filters, and multiple sort options.

 Features:
 - Date range picker
 - Beverage type selection (espresso, pour over, etc.)
 - Bean origin filter
 - Rating filter (1-5 stars)
 - Sort options (date, rating, brew time)
 - Apply and reset actions
 - Glass card sections

 # Usage Example

 ```swift
 @State private var showingFilter = false

 // In your view
 .sheet(isPresented: $showingFilter) {
     FilterBrewsModal(
         onApply: { filters in
             applyFilters(filters)
         },
         onReset: {
             resetFilters()
         }
     )
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct FilterBrewsModal: View {

    /**
     Closure called when filters are applied.
     */
    let onApply: (BrewFilters) -> Void

    /**
     Closure called when filters are reset.
     */
    let onReset: () -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var selectedBeverageTypes: Set<BeverageType> = []
    @State private var selectedOrigins: Set<String> = []
    @State private var minimumRating: Int = 0
    @State private var dateRange: DateRangeOption = .all
    @State private var sortOption: SortOption = .dateNewest

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        dateRangeSection
                        beverageTypeSection
                        originSection
                        ratingSection
                        sortSection

                        actionButtons

                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
            .navigationTitle("Filter & Sort")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(.espresso)
                }
            }
        }
    }

    /**
     Date range filter section.
     */
    private var dateRangeSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Date Range", icon: "calendar")

                VStack(spacing: 8) {
                    ForEach(DateRangeOption.allCases, id: \.self) { option in
                        FilterRow(
                            title: option.displayName,
                            isSelected: dateRange == option
                        ) {
                            dateRange = option
                        }
                    }
                }
            }
        }
    }

    /**
     Beverage type filter section.
     */
    private var beverageTypeSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Beverage Type", icon: "cup.and.saucer")

                FlowLayout(spacing: 8) {
                    ForEach(BeverageType.allCases, id: \.self) { type in
                        GlassPillButton(
                            title: type.displayName,
                            isSelected: selectedBeverageTypes.contains(type)
                        ) {
                            toggleBeverageType(type)
                        }
                    }
                }
            }
        }
    }

    /**
     Bean origin filter section.
     */
    private var originSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Bean Origin", icon: "globe")

                FlowLayout(spacing: 8) {
                    ForEach(commonOrigins, id: \.self) { origin in
                        GlassPillButton(
                            title: origin,
                            isSelected: selectedOrigins.contains(origin)
                        ) {
                            toggleOrigin(origin)
                        }
                    }
                }
            }
        }
    }

    /**
     Rating filter section.
     */
    private var ratingSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Minimum Rating", icon: "star")

                HStack(spacing: 12) {
                    ForEach(0...5, id: \.self) { rating in
                        RatingButton(
                            rating: rating,
                            isSelected: minimumRating == rating
                        ) {
                            minimumRating = rating
                        }
                    }
                }
            }
        }
    }

    /**
     Sort options section.
     */
    private var sortSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Sort By", icon: "arrow.up.arrow.down")

                VStack(spacing: 8) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        FilterRow(
                            title: option.displayName,
                            isSelected: sortOption == option
                        ) {
                            sortOption = option
                        }
                    }
                }
            }
        }
    }

    /**
     Apply and reset action buttons.
     */
    private var actionButtons: some View {
        VStack(spacing: 12) {
            GlassButton(
                title: "Apply Filters",
                icon: "checkmark.circle.fill",
                style: .primary,
                size: .large
            ) {
                applyFilters()
            }

            GlassButton(
                title: "Reset All",
                icon: "arrow.counterclockwise",
                size: .medium
            ) {
                resetAllFilters()
            }
        }
    }

    /**
     Toggle beverage type selection.
     */
    private func toggleBeverageType(_ type: BeverageType) {
        if selectedBeverageTypes.contains(type) {
            selectedBeverageTypes.remove(type)
        } else {
            selectedBeverageTypes.insert(type)
        }
    }

    /**
     Toggle origin selection.
     */
    private func toggleOrigin(_ origin: String) {
        if selectedOrigins.contains(origin) {
            selectedOrigins.remove(origin)
        } else {
            selectedOrigins.insert(origin)
        }
    }

    /**
     Apply current filters.
     */
    private func applyFilters() {
        let filters = BrewFilters(
            beverageTypes: Array(selectedBeverageTypes),
            origins: Array(selectedOrigins),
            minimumRating: minimumRating,
            dateRange: dateRange,
            sortOption: sortOption
        )
        onApply(filters)
        dismiss()
    }

    /**
     Reset all filters to defaults.
     */
    private func resetAllFilters() {
        selectedBeverageTypes.removeAll()
        selectedOrigins.removeAll()
        minimumRating = 0
        dateRange = .all
        sortOption = .dateNewest
        onReset()
    }

    /**
     Common coffee bean origins.
     */
    private var commonOrigins: [String] {
        [
            "Ethiopia",
            "Colombia",
            "Kenya",
            "Guatemala",
            "Brazil",
            "Costa Rica",
            "Rwanda",
            "Indonesia"
        ]
    }
}

/**
 Section header with icon and title.
 */
private struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.espresso)

            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
        }
    }
}

/**
 Filter selection row.
 */
private struct FilterRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.espresso)
                } else {
                    Image(systemName: "circle")
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.espresso.opacity(0.1))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/**
 Rating selection button.
 */
private struct RatingButton: View {
    let rating: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                if rating == 0 {
                    Text("Any")
                        .font(.caption.weight(.medium))
                } else {
                    HStack(spacing: 2) {
                        ForEach(0..<rating, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.caption2)
                        }
                    }
                }

                Text(rating == 0 ? "All" : "\(rating)+")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.espresso.opacity(0.2))
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Material.ultraThinMaterial)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        isSelected ? .espresso : .white.opacity(0.2),
                        lineWidth: isSelected ? 2 : 1
                    )
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? .espresso : .primary)
    }
}

/**
 Flow layout for wrapping pill buttons.
 */
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: result.positions[index], proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

/**
 Brew filter configuration.
 */
struct BrewFilters {
    let beverageTypes: [BeverageType]
    let origins: [String]
    let minimumRating: Int
    let dateRange: DateRangeOption
    let sortOption: SortOption
}

/**
 Beverage type options.
 */
enum BeverageType: String, CaseIterable {
    case espresso
    case pourOver
    case aeropress
    case frenchPress
    case coldBrew
    case moka

    var displayName: String {
        switch self {
        case .espresso: return "Espresso"
        case .pourOver: return "Pour Over"
        case .aeropress: return "Aeropress"
        case .frenchPress: return "French Press"
        case .coldBrew: return "Cold Brew"
        case .moka: return "Moka Pot"
        }
    }
}

/**
 Date range filter options.
 */
enum DateRangeOption: CaseIterable {
    case all
    case today
    case thisWeek
    case thisMonth
    case lastMonth

    var displayName: String {
        switch self {
        case .all: return "All Time"
        case .today: return "Today"
        case .thisWeek: return "This Week"
        case .thisMonth: return "This Month"
        case .lastMonth: return "Last Month"
        }
    }
}

/**
 Sort option for brew list.
 */
enum SortOption: CaseIterable {
    case dateNewest
    case dateOldest
    case ratingHighest
    case ratingLowest
    case brewTime

    var displayName: String {
        switch self {
        case .dateNewest: return "Date (Newest First)"
        case .dateOldest: return "Date (Oldest First)"
        case .ratingHighest: return "Rating (Highest First)"
        case .ratingLowest: return "Rating (Lowest First)"
        case .brewTime: return "Brew Time"
        }
    }
}

#Preview("Filter Modal") {
    FilterBrewsModal(
        onApply: { filters in
            print("Applied filters: \(filters)")
        },
        onReset: {
            print("Reset filters")
        }
    )
    .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    FilterBrewsModal(
        onApply: { _ in },
        onReset: {}
    )
    .preferredColorScheme(.light)
}
