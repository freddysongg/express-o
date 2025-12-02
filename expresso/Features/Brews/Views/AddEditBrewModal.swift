import SwiftUI

/**
 Comprehensive modal for adding or editing brew logs.

 Features two main sections:
 - Section 1: Beverage type, milk selection, ratings, and notes
 - Section 2: Equipment settings and brewing parameters

 Implements premium glass morphism design with smooth animations
 and interactive controls matching reference design.

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct AddEditBrewModal: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedBeverage = "Espresso"
    @State private var selectedMilkType = "Dairy"
    @State private var overallRating = 4
    @State private var acidityLevel: Double = 7.0
    @State private var bodyLevel: Double = 8.0
    @State private var sweetnessLevel: Double = 6.0
    @State private var tasteNotes = ""

    @State private var grindSize: Double = 5.0
    @State private var doseWeight: Double = 18.0
    @State private var rpm: Double = 300
    @State private var temperature: Double = 93
    @State private var preInfusion: Double = 8
    @State private var pressure: Double = 9
    @State private var brewTime: Double = 28
    @State private var output: Double = 40

    @State private var currentSection = 0

    let isEditMode: Bool
    let selectedDate = Date()
    let selectedCoffee = "Ethiopian Yirgacheffe"

    let beverageTypes = [
        ("Espresso", "☕"),
        ("Cortado", "☕"),
        ("Cappuccino", "☕"),
        ("Flat White", "☕"),
        ("Latte", "☕"),
        ("Americano", "☕"),
        ("Macchiato", "☕")
    ]

    let milkTypes = ["None", "Dairy", "Oat", "Almond", "Soy", "Coconut"]

    init(isEditMode: Bool = false) {
        self.isEditMode = isEditMode
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        dateAndCoffeeHeader
                            .padding(.horizontal)
                            .padding(.top)

                        TabView(selection: $currentSection) {
                            beverageAndRatingSection
                                .tag(0)

                            equipmentSection
                                .tag(1)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .always))
                        .frame(minHeight: 600)

                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationTitle(isEditMode ? "Edit Brew" : "Add Brew")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    GlassButton(title: "Save", style: .primary) {
                        handleSave()
                    }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var dateAndCoffeeHeader: some View {
        GlassCard(padding: 16) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text(selectedCoffee)
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }

                    Spacer()

                    Image(systemName: "cup.and.saucer.fill")
                        .font(.title2)
                        .foregroundStyle(.espresso)
                }
            }
        }
    }

    private var beverageAndRatingSection: some View {
        VStack(spacing: 24) {
            beverageTypeSelector
            milkTypeSelector
            ratingsSection
            tasteNotesSection
        }
        .padding()
    }

    private var beverageTypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Beverage Type")
                .font(.headline)
                .foregroundStyle(.primary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(beverageTypes, id: \.0) { beverage in
                        GlassPillButton(
                            title: "\(beverage.1) \(beverage.0)",
                            isSelected: selectedBeverage == beverage.0
                        ) {
                            withAnimation(.glassSpring) {
                                selectedBeverage = beverage.0
                            }
                        }
                    }
                }
            }
        }
    }

    private var milkTypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Milk Type")
                .font(.headline)
                .foregroundStyle(.primary)

            GlassCard(padding: 0) {
                Menu {
                    ForEach(milkTypes, id: \.self) { milk in
                        Button(milk) {
                            withAnimation(.glassSpring) {
                                selectedMilkType = milk
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedMilkType)
                            .foregroundStyle(.primary)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                }
            }
        }
    }

    private var ratingsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Rating & Notes")
                .font(.headline)
                .foregroundStyle(.primary)

            GlassCard {
                VStack(spacing: 20) {
                    HStack {
                        Text("Overall Rating")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Spacer()

                        GlassStarRating(rating: $overallRating)
                    }

                    GlassSliderRow(
                        title: "Acidity",
                        value: $acidityLevel,
                        range: 0...10,
                        step: 1
                    )

                    GlassSliderRow(
                        title: "Body",
                        value: $bodyLevel,
                        range: 0...10,
                        step: 1
                    )

                    GlassSliderRow(
                        title: "Sweetness",
                        value: $sweetnessLevel,
                        range: 0...10,
                        step: 1
                    )
                }
            }
        }
    }

    private var tasteNotesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Taste Notes")
                .font(.headline)
                .foregroundStyle(.primary)

            GlassCard(padding: 0) {
                TextField("Add tasting notes...", text: $tasteNotes, axis: .vertical)
                    .lineLimit(3...6)
                    .padding()
                    .foregroundStyle(.primary)
            }
        }
    }

    private var equipmentSection: some View {
        VStack(spacing: 24) {
            equipmentSettings
            brewingParameters
        }
        .padding()
    }

    private var equipmentSettings: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Equipment Settings")
                .font(.headline)
                .foregroundStyle(.primary)

            GlassCard {
                VStack(spacing: 20) {
                    GlassAdjustableSlider(
                        title: "Grind",
                        value: $grindSize,
                        range: 0...10,
                        step: 0.5,
                        format: "%.1f"
                    )

                    GlassAdjustableSlider(
                        title: "Dose Weight",
                        value: $doseWeight,
                        range: 10...25,
                        step: 0.5,
                        format: "%.1fg"
                    )

                    GlassAdjustableSlider(
                        title: "RPM",
                        value: $rpm,
                        range: 100...500,
                        step: 10,
                        format: "%.0f"
                    )
                }
            }
        }
    }

    private var brewingParameters: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Brewing Parameters")
                .font(.headline)
                .foregroundStyle(.primary)

            GlassCard {
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        BrewParameter(title: "Temperature", value: "\(Int(temperature))°C")
                        BrewParameter(title: "Pre-infusion", value: "\(Int(preInfusion))s")
                    }

                    HStack(spacing: 16) {
                        BrewParameter(title: "Pressure", value: "\(Int(pressure)) bar")
                        BrewParameter(title: "Brew Time", value: "\(Int(brewTime))s")
                    }

                    HStack(spacing: 16) {
                        BrewParameter(title: "Output", value: "\(Int(output))g")
                        BrewParameter(title: "Ratio", value: String(format: "1:%.1f", output / doseWeight))
                    }
                }
            }
        }
    }

    private func handleSave() {
        dismiss()
    }
}

/**
 Interactive star rating component with glass styling.
 */
struct GlassStarRating: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...5, id: \.self) { index in
                Button {
                    withAnimation(.glassSpring) {
                        rating = index
                    }
                } label: {
                    Image(systemName: index <= rating ? "star.fill" : "star")
                        .font(.title3)
                        .foregroundStyle(index <= rating ? .espresso : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/**
 Slider row with title and value display.
 */
struct GlassSliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Text("\(Int(value))/10")
                    .font(.subheadline.bold())
                    .foregroundStyle(.espresso)
            }

            GlassSlider(value: $value, range: range, step: step)
        }
    }
}

/**
 Custom glass-styled slider with brown fill.
 */
struct GlassSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .frame(height: 8)
                    .overlay {
                        Capsule()
                            .strokeBorder(.white.opacity(0.2), lineWidth: 1)
                    }

                Capsule()
                    .fill(.espresso.gradient)
                    .frame(
                        width: geometry.size.width * CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound)),
                        height: 8
                    )

                Slider(
                    value: $value,
                    in: range,
                    step: step
                ) {
                    EmptyView()
                }
                .opacity(0.011)
            }
        }
        .frame(height: 8)
    }
}

/**
 Adjustable slider with increment/decrement buttons.
 */
struct GlassAdjustableSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: String

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                HStack(spacing: 12) {
                    GlassCircleButton(icon: "minus", size: 32) {
                        withAnimation(.glassSpring) {
                            value = max(range.lowerBound, value - step)
                        }
                    }

                    Text(String(format: format, value))
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(minWidth: 60)

                    GlassCircleButton(icon: "plus", size: 32) {
                        withAnimation(.glassSpring) {
                            value = min(range.upperBound, value + step)
                        }
                    }
                }
            }

            GlassSlider(value: $value, range: range, step: step)
        }
    }
}

/**
 Display component for brewing parameter values.
 */
struct BrewParameter: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .glassBackground(cornerRadius: 12)
    }
}


#Preview("Add Brew Mode") {
    AddEditBrewModal(isEditMode: false)
        .preferredColorScheme(.dark)
}

#Preview("Edit Brew Mode") {
    AddEditBrewModal(isEditMode: true)
        .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    AddEditBrewModal(isEditMode: false)
        .preferredColorScheme(.light)
}
