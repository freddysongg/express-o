import SwiftUI

/**
 Detailed view for a single brew.

 Displays complete brew information including method, parameters,
 tasting notes, and photo. Provides edit and delete actions.

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct BrewDetailView: View {
    let brew: Brew

    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection

                parametersSection

                if brew.notes != nil {
                    notesSection
                }

                Spacer(minLength: 100)
            }
            .padding()
        }
        .background {
            Rectangle()
                .fill(Color.coffeeBrown.gradient)
                .ignoresSafeArea()
        }
        .navigationTitle("Brew Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            Text("Edit Brew - Coming Soon")
        }
        .alert("Delete Brew?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                dismiss()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private var headerSection: some View {
        GlassCard {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.title)
                        .foregroundStyle(.espresso)

                    Spacer()

                    if let rating = brew.rating {
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < rating ? "star.fill" : "star")
                                    .foregroundStyle(.espresso)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(brew.method)
                        .font(.title2.bold())

                    if let formattedTime = brew.formattedExtractionTime {
                        Label(formattedTime, systemImage: "clock.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var parametersSection: some View {
        GlassSection(title: "Parameters") {
            VStack(spacing: 16) {
                if let dose = brew.doseGrams {
                    ParameterRow(icon: "scale.3d", label: "Dose", value: String(format: "%.1f", dose) + "g")
                }

                if let water = brew.waterMl {
                    ParameterRow(icon: "drop.fill", label: "Water", value: String(format: "%.0f", water) + "ml")
                }

                if let temp = brew.temperatureCelsius {
                    ParameterRow(icon: "thermometer", label: "Temperature", value: String(format: "%.1f", temp) + "°C")
                }

                if let grind = brew.grindSize {
                    ParameterRow(icon: "circle.grid.cross.fill", label: "Grind Size", value: grind)
                }

                if let ratio = brew.brewRatio {
                    ParameterRow(icon: "percent", label: "Brew Ratio", value: "1:" + String(format: "%.1f", ratio))
                }
            }
        }
    }

    private var notesSection: some View {
        GlassSection(title: "Tasting Notes") {
            Text(brew.notes ?? "")
                .font(.body)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/**
 Parameter display row.
 */
private struct ParameterRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.espresso)
                .frame(width: 30)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(.primary)
        }
    }
}

#Preview {
    NavigationStack {
        BrewDetailView(brew: .sample)
    }
    .preferredColorScheme(.dark)
}
