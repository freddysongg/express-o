import SwiftUI

/**
 Simple modal for adding a new bean to the collection.

 Features:
 - Bean name input
 - Roaster selection
 - Origin input
 - Roast level picker
 - Roast date picker
 - Flavor notes input
 - Processing method picker
 - Altitude input
 - Glass morphism styling
 - Form validation

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct AddBeanModalSimple: View {
    @Environment(\.dismiss) private var dismiss

    @State private var beanName = ""
    @State private var selectedRoaster: Roaster?
    @State private var origin = ""
    @State private var roastLevel = "Medium"
    @State private var roastDate = Date()
    @State private var flavorNotes = ""
    @State private var processMethod = "Washed"
    @State private var altitude = ""

    let roasters: [Roaster]
    let onSave: (Bean) -> Void

    private let roastLevels = ["Light", "Light-Medium", "Medium", "Medium-Dark", "Dark"]
    private let processMethods = ["Washed", "Natural", "Honey", "Semi-Washed", "Anaerobic", "Mixed"]

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Bean Name")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                TextField("e.g., Ethiopian Yirgacheffe", text: $beanName)
                                    .textFieldStyle(SimpleGlassTextFieldStyle())
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Roaster")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                Menu {
                                    ForEach(roasters) { roaster in
                                        Button(roaster.name) {
                                            selectedRoaster = roaster
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedRoaster?.name ?? "Select Roaster")
                                            .foregroundStyle(selectedRoaster == nil ? .secondary : .primary)

                                        Spacer()

                                        Image(systemName: "chevron.down")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(12)
                                    .background {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                    }
                                }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Origin")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                TextField("e.g., Ethiopia, Brazil, Blend", text: $origin)
                                    .textFieldStyle(SimpleGlassTextFieldStyle())
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Roast Level")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                Picker("Roast Level", selection: $roastLevel) {
                                    ForEach(roastLevels, id: \.self) { level in
                                        Text(level).tag(level)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Roast Date")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                DatePicker("", selection: $roastDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Flavor Notes")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                TextField("e.g., Chocolate, Caramel, Nuts", text: $flavorNotes)
                                    .textFieldStyle(SimpleGlassTextFieldStyle())

                                Text("Separate with commas")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Processing Method")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                Menu {
                                    ForEach(processMethods, id: \.self) { method in
                                        Button(method) {
                                            processMethod = method
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(processMethod)
                                            .foregroundStyle(.primary)

                                        Spacer()

                                        Image(systemName: "chevron.down")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(12)
                                    .background {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                    }
                                }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Altitude (m)")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)

                                TextField("1200", text: $altitude)
                                    .textFieldStyle(SimpleGlassTextFieldStyle())
                                    .keyboardType(.numberPad)
                            }
                        }

                        HStack(spacing: 12) {
                            GlassButton(
                                title: "Cancel",
                                style: .standard,
                                size: .large
                            ) {
                                dismiss()
                            }

                            GlassButton(
                                title: "Save Bean",
                                icon: "checkmark",
                                style: .primary,
                                size: .large
                            ) {
                                saveBean()
                            }
                            .disabled(beanName.isEmpty || selectedRoaster == nil)
                            .opacity(beanName.isEmpty || selectedRoaster == nil ? 0.5 : 1.0)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24) // Added extra horizontal padding
                    .padding(.vertical)
                }
            }
            .navigationTitle("Add Bean")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func saveBean() {
        guard let roaster = selectedRoaster else { return }

        let notes = flavorNotes
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }

        let bean = Bean(
            userId: UUID(),
            roasterId: roaster.id,
            name: beanName,
            origin: origin.isEmpty ? nil : origin,
            roastLevel: roastLevel,
            roastDate: roastDate,
            flavorNotes: notes,
            processMethod: processMethod,
            elevationMeters: Int(altitude)
        )

        onSave(bean)
        dismiss()
    }
}

/**
 Simple text field style with glass morphism.
 */
struct SimpleGlassTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            }
    }
}

#Preview("Add Bean Modal") {
    AddBeanModalSimple(
        roasters: Roaster.samples,
        onSave: { bean in
            print("Saved bean: \(bean.name)")
        }
    )
    .preferredColorScheme(.dark)
}
