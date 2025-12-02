import SwiftUI

/**
 Profile & Insights modal with activity tracking, statistics, and analytics.

 Features comprehensive user insights including:
 - Weekly calendar selector with current day highlight
 - GitHub-style activity heatmap for yearly overview
 - Top origins by brew count with horizontal bar charts
 - Favorite flavor profiles with percentage bars

 Design:
 - Glass morphism styling throughout
 - Smooth scroll with section separations
 - Coffee-themed color palette
 - Responsive bar chart visualizations

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct ProfileInsightsModal: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        weekCalendarSection

                        activityHeatmapSection

                        topOriginsSection

                        flavorProfilesSection

                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile & Insights")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var weekCalendarSection: some View {
        GlassSection {
            WeekCalendarView(selectedDate: $selectedDate)
        }
        .glassAppear(delay: 0.1)
    }

    private var activityHeatmapSection: some View {
        GlassSection(title: "2024 Activity") {
            ActivityHeatmapView(activityData: sampleActivityData)
        }
        .glassAppear(delay: 0.2)
    }

    private var topOriginsSection: some View {
        GlassSection(title: "Top Origins by # Brews") {
            VStack(spacing: 16) {
                ForEach(sampleOrigins) { origin in
                    OriginBarChartRow(origin: origin)
                }
            }
        }
        .glassAppear(delay: 0.3)
    }

    private var flavorProfilesSection: some View {
        GlassSection(title: "Favorite Flavor Profiles") {
            VStack(spacing: 16) {
                ForEach(sampleFlavors) { flavor in
                    FlavorBarRow(flavor: flavor)
                }
            }
        }
        .glassAppear(delay: 0.4)
    }
}

/**
 Week calendar selector with current day highlight.
 */
struct WeekCalendarView: View {
    @Binding var selectedDate: Date

    private let calendar = Calendar.current
    private let today = Date()

    private var weekDays: [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfMonth, for: selectedDate) else {
            return []
        }

        var days: [Date] = []
        var currentDate = weekInterval.start

        while currentDate <= weekInterval.end {
            days.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }

        return Array(days.prefix(7))
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(weekDays, id: \.self) { date in
                    WeekDayCell(
                        date: date,
                        isToday: calendar.isDate(date, inSameDayAs: today),
                        isSelected: calendar.isDate(date, inSameDayAs: selectedDate)
                    )
                    .onTapGesture {
                        withAnimation(.glassSpring) {
                            selectedDate = date
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

/**
 Individual day cell in week calendar.
 */
struct WeekDayCell: View {
    let date: Date
    let isToday: Bool
    let isSelected: Bool

    private let calendar = Calendar.current

    private var dayNumber: String {
        String(calendar.component(.day, from: date))
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(dayNumber)
                .font(.headline.bold())
                .foregroundStyle(isToday ? .white : .primary)

            Circle()
                .fill(isToday ? Color.espresso : Color.clear)
                .frame(width: 4, height: 4)
        }
        .frame(width: 50, height: 70)
        .background {
            if isToday {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.espresso.opacity(0.2))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            }
        }
        .overlay {
            if isToday {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.espresso, lineWidth: 2)
            }
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

/**
 GitHub-style activity heatmap for yearly overview.
 */
struct ActivityHeatmapView: View {
    let activityData: [ActivityDay]

    private let columns = 52
    private let rows = 7
    private let cellSize: CGFloat = 12
    private let cellSpacing: CGFloat = 3

    private var weeks: [[ActivityDay?]] {
        var result: [[ActivityDay?]] = Array(repeating: Array(repeating: nil, count: rows), count: columns)

        let calendar = Calendar.current
        let startOfYear = calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!

        for week in 0..<columns {
            for day in 0..<rows {
                guard let date = calendar.date(byAdding: .day, value: week * 7 + day, to: startOfYear) else { continue }

                if let activity = activityData.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
                    result[week][day] = activity
                } else {
                    result[week][day] = ActivityDay(date: date, brewCount: 0)
                }
            }
        }

        return result
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: cellSpacing) {
                    ForEach(0..<columns, id: \.self) { week in
                        VStack(spacing: cellSpacing) {
                            ForEach(0..<rows, id: \.self) { day in
                                if let activity = weeks[week][day] {
                                    HeatmapCell(brewCount: activity.brewCount)
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 8) {
                    Text("Less")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 3) {
                        ForEach(0..<5) { level in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(colorForLevel(level))
                                .frame(width: cellSize, height: cellSize)
                        }
                    }

                    Text("More")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 4)
        }
    }

    private func colorForLevel(_ level: Int) -> Color {
        switch level {
        case 0: return Color.secondary.opacity(0.1)
        case 1: return Color.espresso.opacity(0.3)
        case 2: return Color.espresso.opacity(0.5)
        case 3: return Color.espresso.opacity(0.7)
        default: return Color.espresso
        }
    }
}

/**
 Individual heatmap cell with color intensity based on brew count.
 */
struct HeatmapCell: View {
    let brewCount: Int

    private var intensity: Color {
        switch brewCount {
        case 0: return Color.secondary.opacity(0.1)
        case 1...2: return Color.espresso.opacity(0.3)
        case 3...4: return Color.espresso.opacity(0.5)
        case 5...6: return Color.espresso.opacity(0.7)
        default: return Color.espresso
        }
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(intensity)
            .frame(width: 12, height: 12)
    }
}

/**
 Origin statistics bar chart row with country flag and brew count.
 */
struct OriginBarChartRow: View {
    let origin: OriginStat

    private let maxBrewCount: CGFloat = 100

    private var barWidth: CGFloat {
        CGFloat(origin.brewCount) / maxBrewCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Text(origin.flagEmoji)
                    .font(.title2)

                Text(origin.country)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)

                Spacer()

                Text("\(origin.brewCount)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.espresso)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Material.ultraThinMaterial)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color.espresso, Color.espresso.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * barWidth, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

/**
 Flavor profile bar row with percentage indicator.
 */
struct FlavorBarRow: View {
    let flavor: FlavorProfile

    private var barWidth: CGFloat {
        CGFloat(flavor.percentage) / 100.0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(flavor.name)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)

                Spacer()

                Text("\(flavor.percentage)%")
                    .font(.subheadline.bold())
                    .foregroundStyle(.espresso)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Material.ultraThinMaterial)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color.roastOrange, Color.espresso],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * barWidth, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

/**
 Data model for daily activity tracking.
 */
struct ActivityDay: Identifiable {
    let id = UUID()
    let date: Date
    let brewCount: Int
}

/**
 Data model for origin statistics.
 */
struct OriginStat: Identifiable {
    let id = UUID()
    let country: String
    let flagEmoji: String
    let brewCount: Int
}

/**
 Data model for flavor profiles.
 */
struct FlavorProfile: Identifiable {
    let id = UUID()
    let name: String
    let percentage: Int
}

/**
 Sample data for previews and development.
 */
private let sampleActivityData: [ActivityDay] = {
    let calendar = Calendar.current
    let startDate = calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!
    var data: [ActivityDay] = []

    for day in 0..<365 {
        guard let date = calendar.date(byAdding: .day, value: day, to: startDate) else { continue }
        let brewCount = Int.random(in: 0...8)
        data.append(ActivityDay(date: date, brewCount: brewCount))
    }

    return data
}()

private let sampleOrigins = [
    OriginStat(country: "Ethiopia", flagEmoji: "🇪🇹", brewCount: 82),
    OriginStat(country: "Guatemala", flagEmoji: "🇬🇹", brewCount: 56),
    OriginStat(country: "Brazil", flagEmoji: "🇧🇷", brewCount: 48),
    OriginStat(country: "Colombia", flagEmoji: "🇨🇴", brewCount: 37),
    OriginStat(country: "Kenya", flagEmoji: "🇰🇪", brewCount: 25)
]

private let sampleFlavors = [
    FlavorProfile(name: "Chocolate", percentage: 78),
    FlavorProfile(name: "Caramel", percentage: 65),
    FlavorProfile(name: "Citrus", percentage: 52),
    FlavorProfile(name: "Floral", percentage: 41)
]

#Preview("Profile & Insights Modal") {
    ProfileInsightsModal()
        .preferredColorScheme(.dark)
}

#Preview("Week Calendar") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        GlassSection {
            WeekCalendarView(selectedDate: .constant(Date()))
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Activity Heatmap") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        GlassSection(title: "2024 Activity") {
            ActivityHeatmapView(activityData: sampleActivityData)
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Origin Charts") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        GlassSection(title: "Top Origins by # Brews") {
            VStack(spacing: 16) {
                ForEach(sampleOrigins) { origin in
                    OriginBarChartRow(origin: origin)
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}

#Preview("Flavor Profiles") {
    ZStack {
        Rectangle()
            .fill(Color.coffeeBrown.gradient)
            .ignoresSafeArea()

        GlassSection(title: "Favorite Flavor Profiles") {
            VStack(spacing: 16) {
                ForEach(sampleFlavors) { flavor in
                    FlavorBarRow(flavor: flavor)
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
