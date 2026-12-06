import Combine
import Foundation

@MainActor
final class TaskListViewModel: ObservableObject {
    @Published var isPresentingCreateTask = false
    @Published var taskBeingEdited: TaskItem?

    let navigationTitle = "Tasks"
    let emptyStateTitle = "No tasks yet"
    let emptyStateMessage = "Your tasks will appear here."
    let createTaskButtonTitle = "New Task"
    let createTaskButtonSymbolName = "plus"

    let screenAccessibilityIdentifier = "taskList.screen"
    let listAccessibilityIdentifier = "taskList.list"
    let emptyStateAccessibilityIdentifier = "taskList.emptyState"
    let createTaskButtonAccessibilityIdentifier = "taskList.createTaskButton"
    let createTaskSheetAccessibilityIdentifier = "taskList.createTaskSheet"
    let editTaskSheetAccessibilityIdentifier = "taskList.editTaskSheet"

    func presentCreateTask() {
        isPresentingCreateTask = true
    }

    func presentEditTask(_ task: TaskItem) {
        taskBeingEdited = task
    }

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
