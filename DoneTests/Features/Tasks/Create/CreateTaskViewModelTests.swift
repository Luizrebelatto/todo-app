import SwiftData
import XCTest
#if SWIFT_PACKAGE
@testable import DoneModel
#else
@testable import Done
#endif

@MainActor
final class CreateTaskViewModelTests: XCTestCase {
    func test_emptyTitle_disablesSaveAndDoesNotCreateTask() {
        let viewModel = CreateTaskViewModel()

        XCTAssertFalse(viewModel.canSave)
        XCTAssertNil(viewModel.makeTask())
    }

    func test_whitespaceOnlyTitle_showsValidationAndDisablesSave() {
        let viewModel = CreateTaskViewModel(title: "  \n  ")

        XCTAssertTrue(viewModel.shouldShowTitleValidation)
        XCTAssertFalse(viewModel.canSave)
        XCTAssertNil(viewModel.makeTask())
    }

    func test_validTitle_enablesSaveAndHidesValidation() {
        let viewModel = CreateTaskViewModel(title: "Plan the week")

        XCTAssertTrue(viewModel.canSave)
        XCTAssertFalse(viewModel.shouldShowTitleValidation)
    }

    func test_makeTask_trimsTitleAndPreservesNotes() throws {
        let viewModel = CreateTaskViewModel(
            title: "  Plan the week  ",
            notes: "  Include priorities  "
        )

        let task = try XCTUnwrap(viewModel.makeTask())

        XCTAssertEqual(task.title, "Plan the week")
        XCTAssertEqual(task.notes, "Include priorities")
    }

    func test_makeTask_withBlankNotesStoresNil() throws {
        let viewModel = CreateTaskViewModel(
            title: "Plan the week",
            notes: "  \n  "
        )

        let task = try XCTUnwrap(viewModel.makeTask())

        XCTAssertNil(task.notes)
    }

    func test_createdTask_savesInMemoryWithoutOptionalValues() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: TaskItem.self,
            configurations: configuration
        )
        let context = ModelContext(container)
        let viewModel = CreateTaskViewModel(title: "Review pull request")
        let task = try XCTUnwrap(viewModel.makeTask())

        context.insert(task)
        try context.save()

        let savedTasks = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertEqual(savedTasks.count, 1)
        XCTAssertEqual(savedTasks.first?.title, "Review pull request")
        XCTAssertNil(savedTasks.first?.notes)
    }
}
