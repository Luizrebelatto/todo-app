import Combine
import Foundation

@MainActor
final class CreateTaskViewModel: ObservableObject {
    @Published var title: String
    @Published var notes: String

    let navigationTitle = "New Task"
    let titleLabel = "Title"
    let titlePlaceholder = "What needs to be done?"
    let notesLabel = "Notes"
    let notesPlaceholder = "Add notes"
    let titleValidationMessage = "Enter a title."

    init(title: String = "", notes: String = "") {
        self.title = title
        self.notes = notes
    }

    var canSave: Bool {
        !normalizedTitle.isEmpty
    }

    var shouldShowTitleValidation: Bool {
        !title.isEmpty && normalizedTitle.isEmpty
    }

    func makeTask() -> TaskItem? {
        guard canSave else {
            return nil
        }

        return TaskItem(
            title: normalizedTitle,
            notes: normalizedNotes
        )
    }

    private var normalizedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedNotes: String? {
        let value = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
