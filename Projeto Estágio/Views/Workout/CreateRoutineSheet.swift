import SwiftUI
import SwiftData

struct CreateRoutineSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var onCreated: (() -> Void)? = nil

    @State private var name: String = ""
    @State private var selectedHex: String = "#E84C3D"

    private let palette: [(hex: String, color: Color)] = [
        ("#E84C3D", .gymRed),
        ("#3498DB", .gymBlue),
        ("#27AE60", .gymGreen),
        ("#F39C12", .gymGold)
    ]

    var body: some View {
        VStack(spacing: 16) {
            header

            ScrollView {
                VStack(spacing: 12) {
                    fieldCard(title: "Name") {
                        TextField("e.g. Push Day", text: $name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.gymDark)
                            .textFieldStyle(.plain)
                            .autocorrectionDisabled()
                    }

                    fieldCard(title: "Color") {
                        HStack(spacing: 14) {
                            ForEach(palette, id: \.hex) { entry in
                                colorCircle(hex: entry.hex, color: entry.color)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
            }

            saveButton
                .padding(.horizontal, 14)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gymSurface.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button("Cancel") { dismiss() }
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: "#999999"))
            Spacer()
            Text("New Routine")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Spacer()
            Color.clear.frame(width: 50)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    private func fieldCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#999999"))
            content()
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    private func colorCircle(hex: String, color: Color) -> some View {
        let isSelected = selectedHex == hex
        return Button {
            selectedHex = hex
        } label: {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 36, height: 36)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .overlay(
                Circle().stroke(Color.gymDark.opacity(isSelected ? 0.9 : 0), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("Save")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(canSave ? Color.gymDark : Color.gymDark.opacity(0.4),
                            in: RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!canSave)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let routine = WorkoutRoutine(
            name: trimmed,
            colorHex: selectedHex,
            createdAt: Date(),
            exercises: []
        )
        modelContext.insert(routine)
        try? modelContext.save()

        onCreated?()
        dismiss()
    }
}

#Preview {
    CreateRoutineSheet()
        .modelContainer(for: [
            WorkoutLog.self, Achievement.self, SavedExercise.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
