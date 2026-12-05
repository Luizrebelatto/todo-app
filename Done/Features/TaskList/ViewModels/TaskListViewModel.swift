import Foundation

@MainActor
final class TaskListViewModel: ObservableObject {
    let navigationTitle = "Tasks"
    let emptyStateTitle = "No tasks yet"
    let emptyStateMessage = "Your tasks will appear here."

    func dueDateText(for task: TaskItem) -> String? {
        guard let dueDate = task.dueDate else {
            return nil
        }

        return dueDate.formatted(date: .abbreviated, time: .omitted)
    }
}
