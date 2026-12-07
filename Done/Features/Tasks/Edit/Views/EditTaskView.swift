import SwiftData
import SwiftUI

/// Edits the title and notes of an existing task.
///
/// The form edits copies of the task's values; the task itself is only
/// touched on Save, so Cancel discards changes by simply dismissing.
@MainActor
struct EditTaskView: View {
    private enum Field: Hashable {
        case title
        case notes
    }

    /// The task being edited. Mutated only when Save succeeds validation.
    let task: TaskItem

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel: EditTaskViewModel
    @FocusState private var focusedField: Field?
    @State private var isShowingSaveError = false

    private let onSave: (EditTaskViewModel.ValidatedInput) -> Void

    init(
        task: TaskItem,
        onSave: @escaping (EditTaskViewModel.ValidatedInput) -> Void = { _ in }
    ) {
        self.task = task
        self.onSave = onSave
        _viewModel = StateObject(wrappedValue: EditTaskViewModel(task: task))
    }

    /// Injects a preconfigured view model, for previews and tests.
    init(
        task: TaskItem,
        viewModel: EditTaskViewModel,
        onSave: @escaping (EditTaskViewModel.ValidatedInput) -> Void = { _ in }
    ) {
        self.task = task
        self.onSave = onSave
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: DoneSpacing.small) {
                    Text(viewModel.titleLabel)
                        .font(DoneTypography.rowTitle)
                        .foregroundStyle(DoneColors.primaryText)

                    TextField(
                        viewModel.titlePlaceholder,
                        text: $viewModel.title
                    )
                    .focused($focusedField, equals: .title)
                    .submitLabel(.done)
                    .textInputAutocapitalization(.sentences)
                    .onSubmit(saveChanges)
                    .accessibilityIdentifier(
                        viewModel.titleFieldAccessibilityIdentifier
                    )
                    .accessibilityHint(viewModel.titleFieldAccessibilityHint)

                    if viewModel.shouldShowTitleValidation {
                        Text(viewModel.titleValidationMessage)
                            .font(DoneTypography.metadata)
                            .foregroundStyle(DoneColors.secondaryText)
                            .accessibilityIdentifier(
                                viewModel.titleValidationAccessibilityIdentifier
                            )
                    }
                }
                .padding(.vertical, DoneSpacing.extraSmall)

                VStack(alignment: .leading, spacing: DoneSpacing.small) {
                    Text(viewModel.notesLabel)
                        .font(DoneTypography.rowTitle)
                        .foregroundStyle(DoneColors.primaryText)

                    TextField(
                        viewModel.notesPlaceholder,
                        text: $viewModel.notes,
                        axis: .vertical
                    )
                    .focused($focusedField, equals: .notes)
                    .lineLimit(3...6)
                    .textInputAutocapitalization(.sentences)
                    .accessibilityIdentifier(
                        viewModel.notesFieldAccessibilityIdentifier
                    )
                }
                .padding(.vertical, DoneSpacing.extraSmall)
            }
            .listRowBackground(DoneColors.surface)
        }
        .accessibilityIdentifier(viewModel.formAccessibilityIdentifier)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(DoneColors.canvas)
        .navigationTitle(viewModel.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel, action: cancelChanges)
                    .accessibilityIdentifier(
                        viewModel.cancelButtonAccessibilityIdentifier
                    )
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: saveChanges)
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier(
                        viewModel.saveButtonAccessibilityIdentifier
                    )
            }
        }
        .tint(DoneColors.accent)
        .alert("Unable to Save Task", isPresented: $isShowingSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The changes couldn't be saved. Try again.")
        }
        .onAppear {
            focusedField = .title
        }
    }

    private func saveChanges() {
        guard let input = viewModel.validatedInput() else {
            focusedField = .title
            return
        }

        let previousTitle = task.title
        let previousNotes = task.notes
        input.apply(to: task)

        do {
            try modelContext.save()
            onSave(input)
            dismiss()
        } catch {
            task.title = previousTitle
            task.notes = previousNotes
            isShowingSaveError = true
        }
    }

    private func cancelChanges() {
        viewModel.resetToOriginalValues()
        dismiss()
    }
}

#Preview("Edit Task — Light") {
    let sample = EditTaskPreviewData.taskWithNotes()

    NavigationStack {
        EditTaskView(task: sample.task)
    }
    .modelContainer(sample.container)
    .preferredColorScheme(.light)
}

#Preview("Edit Task — Dark") {
    let sample = EditTaskPreviewData.taskWithNotes()

    NavigationStack {
        EditTaskView(task: sample.task)
    }
    .modelContainer(sample.container)
    .preferredColorScheme(.dark)
}

#Preview("Edit Task — No Notes") {
    let sample = EditTaskPreviewData.taskWithoutNotes()

    NavigationStack {
        EditTaskView(task: sample.task)
    }
    .modelContainer(sample.container)
}

#Preview("Edit Task — Cleared Title") {
    let sample = EditTaskPreviewData.taskWithNotes()

    NavigationStack {
        EditTaskView(
            task: sample.task,
            viewModel: EditTaskViewModel(
                taskIdentifier: sample.task.identifier,
                title: "",
                notes: sample.task.notes
            )
        )
    }
    .modelContainer(sample.container)
}

@MainActor
private enum EditTaskPreviewData {
    struct Sample {
        let container: ModelContainer
        let task: TaskItem
    }

    static func taskWithNotes() -> Sample {
        makeSample(
            TaskItem(
                title: "Plan the week",
                notes: "Choose the three most important tasks",
                creationDate: Date(timeIntervalSince1970: 1_735_689_600)
            )
        )
    }

    static func taskWithoutNotes() -> Sample {
        makeSample(
            TaskItem(
                title: "Review project notes",
                creationDate: Date(timeIntervalSince1970: 1_735_603_200)
            )
        )
    }

    private static func makeSample(_ task: TaskItem) -> Sample {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(
            for: TaskItem.self,
            configurations: configuration
        )

        container.mainContext.insert(task)

        return Sample(container: container, task: task)
    }
}
