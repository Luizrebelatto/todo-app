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
                        message: viewModel.emptyStateMessage,
                        accessibilityIdentifier: viewModel.emptyStateAccessibilityIdentifier
                    )
                } else {
                    List(tasks) { task in
                        Button {
                            viewModel.presentEditTask(task)
                        } label: {
                            TaskRowView(
                                title: task.title,
                                notes: viewModel.notesText(for: task),
                                isCompleted: task.isCompleted,
                                completionStatusText: viewModel.completionStatusText(for: task),
                                accessibilityIdentifier: viewModel.rowAccessibilityIdentifier(for: task)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.insetGrouped)
                    .accessibilityIdentifier(viewModel.listAccessibilityIdentifier)
                }
            }
            .background(DoneColors.canvas)
            .navigationTitle(viewModel.navigationTitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(
                        viewModel.createTaskButtonTitle,
                        systemImage: viewModel.createTaskButtonSymbolName,
                        action: viewModel.presentCreateTask
                    )
                    .accessibilityIdentifier(
                        viewModel.createTaskButtonAccessibilityIdentifier
                    )
                }
            }
            .sheet(isPresented: $viewModel.isPresentingCreateTask) {
                NavigationStack {
                    CreateTaskView()
                }
                .accessibilityIdentifier(
                    viewModel.createTaskSheetAccessibilityIdentifier
                )
            }
            .sheet(item: $viewModel.taskBeingEdited) { task in
                NavigationStack {
                    EditTaskView(task: task)
                }
                .accessibilityIdentifier(
                    viewModel.editTaskSheetAccessibilityIdentifier
                )
            }
        }
        .tint(DoneColors.accent)
        .accessibilityIdentifier(viewModel.screenAccessibilityIdentifier)
    }
}

#Preview("Tasks") {
    TaskListView()
        .modelContainer(TaskListPreviewData.containerWithSampleTasks())
}

#Preview("Empty list") {
    TaskListView()
        .modelContainer(TaskListPreviewData.emptyContainer())
}

@MainActor
private enum TaskListPreviewData {
    static func containerWithSampleTasks() -> ModelContainer {
        let container = emptyContainer()
        let context = container.mainContext

        context.insert(
            TaskItem(
                title: "Plan the week",
                notes: "Choose the three most important tasks",
                creationDate: Date(timeIntervalSince1970: 1_735_689_600)
            )
        )
        context.insert(
            TaskItem(
                title: "Review project notes",
                creationDate: Date(timeIntervalSince1970: 1_735_603_200),
                isCompleted: true,
                completionDate: Date(timeIntervalSince1970: 1_735_646_400)
            )
        )

        return container
    }

    static func emptyContainer() -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try! ModelContainer(for: TaskItem.self, configurations: configuration)
    }
}
