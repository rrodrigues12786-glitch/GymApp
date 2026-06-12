import SwiftUI
import SwiftData

struct BuildRoutineView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var onSaved: (() -> Void)?

    @State private var viewModel = BuildRoutineViewModel()
    @State private var phase: Phase = .picker

    enum Phase: Hashable { case picker, configure }

    private let palette: [(hex: String, color: Color)] = [
        ("#E84C3D", .gymRed),
        ("#3498DB", .gymBlue),
        ("#27AE60", .gymGreen),
        ("#F39C12", .gymGold)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                segmentedControl
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                Group {
                    switch phase {
                    case .picker: pickerPhase
                    case .configure: configurePhase
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                saveButton
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
            }
            .background(Color.gymSurface.ignoresSafeArea())
            .navigationTitle("Build Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(hex: "#999999"))
                }
                ToolbarItem(placement: .principal) {
                    Text("Build Routine")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.gymDark)
                }
            }
            .task { await viewModel.loadInitial() }
        }
    }

    // MARK: - Segmented control

    private var segmentedControl: some View {
        HStack(spacing: 6) {
            segmentPill(title: "Add Exercises", phase: .picker)
            segmentPill(title: "My Routine (\(viewModel.selectedItems.count))", phase: .configure)
        }
        .padding(4)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 2, y: 1)
    }

    private func segmentPill(title: String, phase target: Phase) -> some View {
        let isActive = phase == target
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) { phase = target }
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isActive ? .white : Color(hex: "#888888"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isActive ? Color.gymDark : Color.gymSurface)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Phase 1 — Picker

    private var pickerPhase: some View {
        VStack(spacing: 10) {
            searchBar
                .padding(.horizontal, 14)

            categoryChips

            if viewModel.isLoading && viewModel.allExercises.isEmpty {
                Spacer()
                ProgressView()
                Spacer()
            } else if let error = viewModel.errorMessage, viewModel.allExercises.isEmpty {
                Spacer()
                ErrorBannerView(message: error) {
                    Task { await viewModel.loadInitial() }
                }
                .padding(.horizontal, 14)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.filteredExercises) { exercise in
                            exerciseRow(exercise)
                                .onAppear {
                                    if exercise.id == viewModel.allExercises.last?.id {
                                        Task { await viewModel.loadNextPage() }
                                    }
                                }
                        }
                        if viewModel.isLoadingMore {
                            ProgressView().padding(.vertical, 8)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color(hex: "#AAAAAA"))
                .font(.system(size: 14))
            TextField("Search exercises…", text: $viewModel.searchQuery)
                .font(.system(size: 12))
                .foregroundStyle(Color.gymDark)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(hex: "#888888"))
                        .font(.system(size: 14))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                CategoryChipView(
                    name: "All",
                    isSelected: viewModel.selectedCategoryId == nil
                ) {
                    viewModel.selectedCategoryId = nil
                }
                ForEach(viewModel.categories) { category in
                    CategoryChipView(
                        name: category.name,
                        isSelected: viewModel.selectedCategoryId == category.id
                    ) {
                        viewModel.selectedCategoryId = category.id
                    }
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private func exerciseRow(_ exercise: Exercise) -> some View {
        let name = viewModel.exerciseNames[exercise.id] ?? "Exercise #\(exercise.id)"
        let added = viewModel.isAdded(exercise.id)
        return HStack(spacing: 11) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                    .lineLimit(1)
                Text("Category \(exercise.category)")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
            }

            Spacer()

            Button {
                guard !added else { return }
                Task { await viewModel.addExercise(exercise) }
            } label: {
                ZStack {
                    Circle()
                        .fill(added ? Color.gymGreen : Color.gymDark)
                        .frame(width: 32, height: 32)
                    Image(systemName: added ? "checkmark" : "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .buttonStyle(.plain)
            .disabled(added)
            .accessibilityLabel(added ? "Added" : "Add \(name)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    // MARK: - Phase 2 — Configure

    private var configurePhase: some View {
        List {
            Section {
                routineNameCard
                    .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                colorPickerCard
                    .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            if viewModel.selectedItems.isEmpty {
                emptyConfigureState
                    .listRowInsets(EdgeInsets(top: 24, leading: 14, bottom: 24, trailing: 14))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                ForEach(viewModel.selectedItems) { item in
                    configureCard(for: item)
                        .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                .onDelete { offsets in
                    viewModel.removeExercise(at: offsets)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.gymSurface)
    }

    private var routineNameCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ROUTINE NAME")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#999999"))
            TextField("e.g. Push Day", text: $viewModel.routineName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.gymDark)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    private var colorPickerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("COLOR")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#999999"))
            HStack(spacing: 14) {
                ForEach(palette, id: \.hex) { entry in
                    let isSelected = viewModel.selectedColorHex == entry.hex
                    Button {
                        viewModel.selectedColorHex = entry.hex
                    } label: {
                        ZStack {
                            Circle()
                                .fill(entry.color)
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
                    .accessibilityLabel("Color \(entry.hex)\(isSelected ? ", selected" : "")")
                }
                Spacer()
            }
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    private var emptyConfigureState: some View {
        VStack(spacing: 8) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 36))
                .foregroundStyle(Color(hex: "#AAAAAA"))
            Text("No exercises yet")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Text("Switch to Add Exercises to build your routine.")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "#AAAAAA"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    private func configureCard(for item: BuildRoutineViewModel.RoutineItem) -> some View {
        let binding = bindingForItem(id: item.id)
        return VStack(alignment: .leading, spacing: 12) {
            Text(item.name)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                stepperBlock(
                    label: "Sets",
                    value: Text("\(binding.wrappedValue.sets)"),
                    onMinus: { adjustSets(id: item.id, delta: -1) },
                    onPlus: { adjustSets(id: item.id, delta: 1) }
                )
                stepperBlock(
                    label: "Reps",
                    value: Text("\(binding.wrappedValue.reps)"),
                    onMinus: { adjustReps(id: item.id, delta: -1) },
                    onPlus: { adjustReps(id: item.id, delta: 1) }
                )
                stepperBlock(
                    label: "Kg",
                    value: Text(weightString(binding.wrappedValue.weight)),
                    onMinus: { adjustWeight(id: item.id, delta: -2.5) },
                    onPlus: { adjustWeight(id: item.id, delta: 2.5) }
                )
            }
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    private func stepperBlock(
        label: String,
        value: Text,
        onMinus: @escaping () -> Void,
        onPlus: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#AAAAAA"))
            HStack(spacing: 0) {
                Button(action: onMinus) {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.gymDark)
                        .frame(width: 28, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Decrease \(label)")

                value
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                    .frame(maxWidth: .infinity)

                Button(action: onPlus) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.gymDark)
                        .frame(width: 28, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Increase \(label)")
            }
            .background(Color.gymSurface, in: RoundedRectangle(cornerRadius: 8))
        }
        .frame(maxWidth: .infinity)
    }

    private func weightString(_ value: Double) -> String {
        value == value.rounded() ? "\(Int(value))" : String(format: "%.1f", value)
    }

    // MARK: - Mutations

    private func bindingForItem(id: UUID) -> Binding<BuildRoutineViewModel.RoutineItem> {
        Binding(
            get: {
                viewModel.selectedItems.first(where: { $0.id == id })
                    ?? BuildRoutineViewModel.RoutineItem(
                        exercise: Exercise(id: 0, uuid: "", created: "", category: 0, muscles: [], musclesSecondary: [], equipment: []),
                        name: ""
                    )
            },
            set: { newValue in
                if let idx = viewModel.selectedItems.firstIndex(where: { $0.id == id }) {
                    viewModel.selectedItems[idx] = newValue
                }
            }
        )
    }

    private func adjustSets(id: UUID, delta: Int) {
        guard let idx = viewModel.selectedItems.firstIndex(where: { $0.id == id }) else { return }
        viewModel.selectedItems[idx].sets = (viewModel.selectedItems[idx].sets + delta).clamped(to: 1...10)
    }

    private func adjustReps(id: UUID, delta: Int) {
        guard let idx = viewModel.selectedItems.firstIndex(where: { $0.id == id }) else { return }
        viewModel.selectedItems[idx].reps = (viewModel.selectedItems[idx].reps + delta).clamped(to: 1...30)
    }

    private func adjustWeight(id: UUID, delta: Double) {
        guard let idx = viewModel.selectedItems.firstIndex(where: { $0.id == id }) else { return }
        let next = (viewModel.selectedItems[idx].weight + delta).clamped(to: 0...300)
        viewModel.selectedItems[idx].weight = next
    }

    // MARK: - Save

    private var saveButton: some View {
        Button(action: save) {
            Text("Save Routine")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    viewModel.canSave ? Color.gymDark : Color.gymDark.opacity(0.4),
                    in: RoundedRectangle(cornerRadius: 14)
                )
        }
        .disabled(!viewModel.canSave)
    }

    private func save() {
        guard viewModel.canSave else { return }
        let trimmed = viewModel.routineName.trimmingCharacters(in: .whitespaces)

        let routine = WorkoutRoutine(
            name: trimmed,
            colorHex: viewModel.selectedColorHex,
            createdAt: Date(),
            exercises: []
        )
        let routineExercises = viewModel.selectedItems.enumerated().map { index, item in
            RoutineExercise(
                exerciseBaseId: item.exercise.id,
                exerciseName: item.name,
                sets: item.sets,
                reps: item.reps,
                weight: item.weight,
                order: index,
                isCompleted: false
            )
        }
        routine.exercises = routineExercises
        modelContext.insert(routine)
        try? modelContext.save()

        onSaved?()
        dismiss()
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

#Preview {
    BuildRoutineView()
        .modelContainer(for: [
            WorkoutLog.self, Achievement.self, SavedExercise.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
