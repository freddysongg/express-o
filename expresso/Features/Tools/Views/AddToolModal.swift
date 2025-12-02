import SwiftUI

/**
 Modal for adding new tools to the collection.

 Provides a simple form interface for creating new brewing tools
 with type selection, brand/model information, and optional notes.

 Features:
 - Tool type picker
 - Brand and model text fields
 - Notes text editor
 - Photo upload placeholder
 - Save and cancel actions
 - Glass morphism design

 Usage Example:

 ```swift
 .sheet(isPresented: $showingAddTool) {
     AddToolModal(onSave: { tool in
         saveTool(tool)
     })
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct AddToolModal: View {

    /**
     Action to perform when saving a tool.
     */
    let onSave: (Tool) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var selectedType: Tool.ToolType = .grinder
    @State private var brand: String = ""
    @State private var model: String = ""
    @State private var notes: String = ""
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            ZStack {
                Rectangle()
                    .fill(Color.coffeeBrown.gradient)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        typeSection
                        brandSection
                        modelSection
                        notesSection
                        photoSection
                        saveButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Tool")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.primary)
                }
            }
        }
    }

    /**
     Tool type selection section.
     */
    private var typeSection: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Type", systemImage: "tag.fill")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Picker("Tool Type", selection: $selectedType) {
                    ForEach(Tool.ToolType.allCases, id: \.self) { type in
                        HStack {
                            Image(systemName: type.icon)
                            Text(type.rawValue)
                        }
                        .tag(type)
                    }
                }
                .pickerStyle(.menu)
                .tint(.espresso)
            }
        }
    }

    /**
     Brand input section.
     */
    private var brandSection: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Brand", systemImage: "building.2.fill")
                    .font(.headline)
                    .foregroundStyle(.primary)

                TextField("Enter brand name", text: $brand)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.primary.opacity(0.05))
                    }
            }
        }
    }

    /**
     Model input section.
     */
    private var modelSection: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Model", systemImage: "number")
                    .font(.headline)
                    .foregroundStyle(.primary)

                TextField("Enter model name", text: $model)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.primary.opacity(0.05))
                    }
            }
        }
    }

    /**
     Notes input section.
     */
    private var notesSection: some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Specifications", systemImage: "text.alignleft")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("Add key specs like grind size, temperature, etc.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                TextField("e.g., Grind: 5.0 • RPM: 300", text: $notes, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(3...5)
                    .padding(12)
                    .background {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.primary.opacity(0.05))
                    }
            }
        }
    }

    /**
     Photo upload section placeholder.
     */
    private var photoSection: some View {
        GlassCard(padding: 20) {
            VStack(spacing: 16) {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)

                VStack(spacing: 4) {
                    Text("Add Photo")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Coming soon")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }

    /**
     Save button.
     */
    private var saveButton: some View {
        Button {
            saveTool()
        } label: {
            HStack {
                if isSaving {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Add Tool")
                }
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(.espresso.gradient)
            }
        }
        .disabled(isSaving || !isFormValid)
        .opacity(isFormValid ? 1.0 : 0.5)
    }

    /**
     Form validation.
     */
    private var isFormValid: Bool {
        !brand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /**
     Save the new tool.
     */
    private func saveTool() {
        guard isFormValid else { return }

        isSaving = true

        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif

        let newTool = Tool(
            userId: UUID(),
            type: selectedType,
            brand: brand.isEmpty ? nil : brand,
            model: model.isEmpty ? nil : model,
            notes: notes.isEmpty ? nil : notes
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onSave(newTool)
            dismiss()
        }
    }
}

#Preview("Add Tool Modal") {
    AddToolModal { tool in
        print("Saved tool: \(tool.displayName)")
    }
    .preferredColorScheme(.dark)
}
