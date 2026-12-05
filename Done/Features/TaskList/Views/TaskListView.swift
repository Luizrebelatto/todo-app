import SwiftData
import SwiftUI

struct TaskListView: View {
    @Query(sort: \TaskItem.creationDate, order: .reverse)
    private var tasks: [TaskItem]

    @StateObject private var viewModel = TaskListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if tasks.isEmpty {
                    TaskListEmptyState(
                        title: viewModel.emptyStateTitle,
                        message: viewModel.emptyStateMessage
                    )
                } else {
                    List(tasks) { task in
                        TaskListRow(
                            task: task,
                            dueDateText: viewModel.dueDateText(for: task)
                        )
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(DoneColors.canvas)
            .navigationTitle(viewModel.navigationTitle)
        }
        .tint(DoneColors.accent)
    }
}

#Preview("Empty list") {
    TaskListView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
