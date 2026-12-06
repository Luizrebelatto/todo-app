import Foundation
import XCTest
#if SWIFT_PACKAGE
@testable import DoneModel
#else
@testable import Done
#endif

@MainActor
final class TaskListViewModelTests: XCTestCase {
    private let viewModel = TaskListViewModel()

    func test_notesText_whenNotesHaveSurroundingWhitespace_returnsTrimmedNotes() {
        let task = TaskItem(title: "Plan the week", notes: "  Pick priorities\n")

        XCTAssertEqual(viewModel.notesText(for: task), "Pick priorities")
    }

    func test_notesText_whenNotesAreBlank_returnsNil() {
        let task = TaskItem(title: "Plan the week", notes: " \n ")

        XCTAssertNil(viewModel.notesText(for: task))
    }

    func test_completionStatusText_whenTaskIsIncomplete_returnsNotCompleted() {
        let task = TaskItem(title: "Plan the week")

        XCTAssertEqual(viewModel.completionStatusText(for: task), "Not completed")
    }

    func test_completionStatusText_whenTaskIsCompleted_returnsCompleted() {
        let task = TaskItem(title: "Plan the week", isCompleted: true)

        XCTAssertEqual(viewModel.completionStatusText(for: task), "Completed")
    }

    func test_initialState_doesNotPresentTaskCreation() {
        XCTAssertFalse(viewModel.isPresentingCreateTask)
    }

    func test_presentCreateTask_requestsTaskCreationPresentation() {
        let viewModel = TaskListViewModel()

        viewModel.presentCreateTask()

        XCTAssertTrue(viewModel.isPresentingCreateTask)
    }

    func test_createTaskButton_exposesTitleAndAccessibilityIdentifier() {
        XCTAssertEqual(viewModel.createTaskButtonTitle, "New Task")
        XCTAssertEqual(viewModel.createTaskButtonSymbolName, "plus")
        XCTAssertEqual(
            viewModel.createTaskButtonAccessibilityIdentifier,
            "taskList.createTaskButton"
        )
    }

    func test_rowAccessibilityIdentifier_containsStableTaskIdentifier() {
        let identifier = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!
        let task = TaskItem(identifier: identifier, title: "Plan the week")

        XCTAssertEqual(
            viewModel.rowAccessibilityIdentifier(for: task),
            "taskList.row.AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE"
        )
    }
}
