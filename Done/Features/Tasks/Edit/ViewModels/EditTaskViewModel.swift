import Combine
import Foundation

/// Presentation state for editing an existing task.
///
/// The view model holds only value copies of the edited fields, never the
/// `TaskItem` itself, so it stays testable without a `ModelContainer` and
/// keeps persistence out of the presentation layer. The owning view holds the
/// `TaskItem` and applies `validatedInput()` to it when saving.
@MainActor
final class EditTaskViewModel: ObservableObject {
    /// A trimmed, validated snapshot of the form, ready to apply to a task.
    struct ValidatedInput: Equatable {
        let title: String
        let notes: String?

        /// Writes the edited values onto `task`, leaving every other field alone.
        func apply(to task: TaskItem) {
            task.title = title
            task.notes = notes
        }
    }

    @Published var title: String
    @Published var notes: String

    /// Identifies the task being edited, so accessibility identifiers and
    /// future persistence can be scoped to it.
    let taskIdentifier: UUID

    private let originalTitle: String
    private let originalNotes: String

    let navigationTitle = "Edit Task"
    let titleLabel = "Title"
    let titlePlaceholder = "What needs to be done?"
    let notesLabel = "Notes"
    let notesPlaceholder = "Add notes"
    let titleValidationMessage = "Enter a title."

    let formAccessibilityIdentifier = "editTask.form"
    let titleFieldAccessibilityIdentifier = "editTask.titleField"
    let titleValidationAccessibilityIdentifier = "editTask.titleValidationMessage"
    let notesFieldAccessibilityIdentifier = "editTask.notesField"
    let saveButtonAccessibilityIdentifier = "editTask.saveButton"
    let cancelButtonAccessibilityIdentifier = "editTask.cancelButton"

    /// Prepopulates the form from an existing task.
    convenience init(task: TaskItem) {
        self.init(
            taskIdentifier: task.identifier,
            title: task.title,
            notes: task.notes
        )
    }

    /// Prepopulates the form from plain values, for previews and unit tests
    /// that should not need SwiftData.
    init(
        taskIdentifier: UUID = UUID(),
        title: String,
        notes: String? = nil
    ) {
        self.taskIdentifier = taskIdentifier
        self.title = title
        self.notes = notes ?? ""
        originalTitle = title
        originalNotes = notes ?? ""
    }

    /// `true` when the edited title survives trimming.
    var canSave: Bool {
        !normalizedTitle.isEmpty
    }

    /// Shows the validation message whenever the title is blank. An edit form
    /// opens on a title the user already chose, so a blank field here means
    /// they cleared a value that used to be valid and should be told why Save
    /// is unavailable.
    var shouldShowTitleValidation: Bool {
        normalizedTitle.isEmpty
    }

    /// Voices the validation message on the title field itself, so VoiceOver
    /// announces why Save is unavailable instead of leaving the message as
    /// unrelated text elsewhere on the screen.
    var titleFieldAccessibilityHint: String {
        shouldShowTitleValidation ? titleValidationMessage : ""
    }

    /// `true` when either field differs from the task's stored value.
    var hasChanges: Bool {
        normalizedTitle != originalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            || normalizedNotes != normalizedOriginalNotes
    }

    /// The trimmed values to apply to the task, or `nil` when the title is invalid.
    func validatedInput() -> ValidatedInput? {
        guard canSave else {
            return nil
        }

        return ValidatedInput(
            title: normalizedTitle,
            notes: normalizedNotes
        )
    }

    /// Restores both fields to the task's stored values.
    func resetToOriginalValues() {
        title = originalTitle
        notes = originalNotes
    }

    private var normalizedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedNotes: String? {
        normalize(notes)
    }

    private var normalizedOriginalNotes: String? {
        normalize(originalNotes)
    }

    private func normalize(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
