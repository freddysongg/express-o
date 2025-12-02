import SwiftUI

/**
 Modal for editing existing tools.

 Provides an interface for updating tool information including
 type, brand, model, and specifications. Similar to AddToolModal
 but pre-populated with existing tool data.

 Features:
 - Pre-filled form fields
 - Tool type modification
 - Brand/model updates
 - Notes editing
 - Delete tool option
 - Glass morphism design

 Usage Example:

 ```swift
 .sheet(isPresented: $showingEditTool) {
     EditToolModal(
         tool: selectedTool,
         onSave: { updatedTool in
             updateTool(updatedTool)
         },
         onDelete: { tool in
             deleteTool(tool)
         }
     )
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct EditToolModal: View {

    /**
     Tool being edited.
     */
    let tool: Tool

    /**
     Action to perform when saving changes.
     */
    let onSave: (Tool) -> Void

    /**
     Action to perform when deleting the tool.
     */
    let onDelete: (Tool) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var selectedType: Tool.ToolType
    @State private var brand: String
    @State private var model: String
    @State private var notes: String
    @State private var isSaving = false
    @State private var showingDeleteAlert = false

    init(
        tool: Tool,
        onSave: @escaping (Tool) -> Void,
        onDelete: @escaping (Tool) -> Void
    ) {
        self.tool = tool
        self.onSave = onSave
        self.onDelete = onDelete
        self._selectedType = State(initialValue: tool.type)
        self._brand = State(initialValue: tool.brand ?? "")
        self._model = State(initialValue: tool.model ?? "")
        self._notes = State(initialValue: tool.notes ?? "")
    }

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
                        deleteButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Tool")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.primary)
                }
            }
            .alert("Delete Tool", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteTool()
                }
            } message: {
                Text("Are you sure you want to delete \(tool.displayName)? This action cannot be undone.")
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
     Photo section placeholder.
     */
    private var photoSection: some View {
        GlassCard(padding: 20) {
            VStack(spacing: 16) {
                if let photoUrl = tool.photoUrl, !photoUrl.isEmpty {
                    AsyncImage(url: URL(string: photoUrl)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        case .failure, .empty:
                            photoPlaceholder
                        @unknown default:
                            photoPlaceholder
                        }
                    }
                } else {
                    photoPlaceholder
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    /**
     Photo placeholder view.
     */
    private var photoPlaceholder: some View {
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

    /**
     Save button.
     */
    private var saveButton: some View {
        Button {
            saveChanges()
        } label: {
            HStack {
                if isSaving {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Save Changes")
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
     Delete button.
     */
    private var deleteButton: some View {
        Button {
            showingDeleteAlert = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Tool")
            }
            .font(.headline)
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(.red.opacity(0.5), lineWidth: 2)
            }
        }
    }

    /**
     Form validation.
     */
    private var isFormValid: Bool {
        !brand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /**
     Save changes to the tool.
     */
    private func saveChanges() {
        guard isFormValid else { return }

        isSaving = true

        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif

        let updatedTool = Tool(
            id: tool.id,
            userId: tool.userId,
            type: selectedType,
            brand: brand.isEmpty ? nil : brand,
            model: model.isEmpty ? nil : model,
            notes: notes.isEmpty ? nil : notes,
            photoUrl: tool.photoUrl,
            createdAt: tool.createdAt
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onSave(updatedTool)
            dismiss()
        }
    }

    /**
     Delete the tool.
     */
    private func deleteTool() {
        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
        #endif

        onDelete(tool)
        dismiss()
    }
}

#Preview("Edit Tool Modal") {
    EditToolModal(
        tool: Tool.sample,
        onSave: { tool in
            print("Saved: \(tool.displayName)")
        },
        onDelete: { tool in
            print("Deleted: \(tool.displayName)")
        }
    )
    .preferredColorScheme(.dark)
}
