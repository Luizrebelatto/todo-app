import Combine
import Foundation

@MainActor
final class TaskListViewModel: ObservableObject {
    let navigationTitle = "Tasks"
    let emptyStateTitle = "No tasks yet"
    let emptyStateMessage = "Your tasks will appear here."

    let screenAccessibilityIdentifier = "taskList.screen"
    let listAccessibilityIdentifier = "taskList.list"
    let emptyStateAccessibilityIdentifier = "taskList.emptyState"

    func notesText(for task: TaskItem) -> String? {
        guard let notes = task.notes?.trimmingCharacters(in: .whitespacesAndNewlines),
              !notes.isEmpty else {
            return nil
        }

        return notes
    }

    func completionStatusText(for task: TaskItem) -> String {
        task.isCompleted ? "Completed" : "Not completed"
    }

    func rowAccessibilityIdentifier(for task: TaskItem) -> String {
        "taskList.row.\(task.identifier.uuidString)"
    }
}
