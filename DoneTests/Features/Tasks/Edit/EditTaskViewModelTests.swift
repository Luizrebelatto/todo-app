import Foundation
import SwiftData
import XCTest
#if SWIFT_PACKAGE
@testable import DoneModel
#else
@testable import Done
#endif

@MainActor
final class EditTaskViewModelTests: XCTestCase {
    func test_init_prepopulatesFieldsFromTask() {
        let task = TaskItem(title: "Plan the week", notes: "Pick priorities")

        let viewModel = EditTaskViewModel(task: task)

        XCTAssertEqual(viewModel.title, "Plan the week")
        XCTAssertEqual(viewModel.notes, "Pick priorities")
        XCTAssertEqual(viewModel.taskIdentifier, task.identifier)
        XCTAssertFalse(viewModel.hasChanges)
    }

    func test_blankTitle_isInvalid() {
        let viewModel = EditTaskViewModel(title: "Plan the week")

        viewModel.title = "   "

        XCTAssertFalse(viewModel.canSave)
        XCTAssertTrue(viewModel.shouldShowTitleValidation)
        XCTAssertNil(viewModel.validatedInput())
    }

    func test_validatedInput_trimsTitleAndNotes() {
        let viewModel = EditTaskViewModel(title: "Old")

        viewModel.title = "  New title  "
        viewModel.notes = "  New notes  "

        XCTAssertEqual(
            viewModel.validatedInput(),
            EditTaskViewModel.ValidatedInput(title: "New title", notes: "New notes")
        )
    }

    func test_validatedInput_turnsBlankNotesIntoNil() {
        let viewModel = EditTaskViewModel(title: "Old", notes: "Existing")

        viewModel.notes = "  \n "

        XCTAssertEqual(viewModel.validatedInput()?.notes, nil)
    }

    func test_applyingInput_updatesTheExistingTaskInPlace() throws {
        let context = try makeInMemoryContext()
        let creationDate = Date(timeIntervalSince1970: 1_735_689_600)
        let task = TaskItem(
            title: "Plan the week",
            notes: "Pick priorities",
            creationDate: creationDate
        )
        context.insert(task)
        try context.save()

        let viewModel = EditTaskViewModel(task: task)
        viewModel.title = "  Plan the month  "
        viewModel.notes = ""
        try XCTUnwrap(viewModel.validatedInput()).apply(to: task)
        try context.save()

        let tasks = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertEqual(tasks.count, 1)
        XCTAssertEqual(tasks.first?.identifier, task.identifier)
        XCTAssertEqual(tasks.first?.title, "Plan the month")
        XCTAssertNil(tasks.first?.notes)
        XCTAssertEqual(tasks.first?.creationDate, creationDate)
        XCTAssertFalse(try XCTUnwrap(tasks.first).isCompleted)
    }

    func test_invalidInput_leavesTheStoredTaskUnchanged() throws {
        let task = TaskItem(title: "Plan the week", notes: "Pick priorities")
        let viewModel = EditTaskViewModel(task: task)

        viewModel.title = "   "

        XCTAssertNil(viewModel.validatedInput())
        XCTAssertEqual(task.title, "Plan the week")
        XCTAssertEqual(task.notes, "Pick priorities")
    }

    func test_cancelling_discardsUnsavedChanges() {
        let task = TaskItem(title: "Plan the week", notes: "Pick priorities")
        let viewModel = EditTaskViewModel(task: task)

        viewModel.title = "Something else"
        viewModel.notes = "Other notes"
        XCTAssertTrue(viewModel.hasChanges)

        viewModel.resetToOriginalValues()

        XCTAssertEqual(viewModel.title, "Plan the week")
        XCTAssertEqual(viewModel.notes, "Pick priorities")
        XCTAssertFalse(viewModel.hasChanges)
        XCTAssertEqual(task.title, "Plan the week")
        XCTAssertEqual(task.notes, "Pick priorities")
    }

    func test_editingAnExistingTask_keepsListOrderingAndRowText() throws {
        let context = try makeInMemoryContext()
        let older = TaskItem(
            title: "Review project notes",
            creationDate: Date(timeIntervalSince1970: 1_735_603_200)
        )
        let newer = TaskItem(
            title: "Plan the week",
            creationDate: Date(timeIntervalSince1970: 1_735_689_600)
        )
        context.insert(older)
        context.insert(newer)

        let viewModel = EditTaskViewModel(task: older)
        viewModel.title = "Review notes"
        viewModel.notes = "Skim the backlog"
        try XCTUnwrap(viewModel.validatedInput()).apply(to: older)
        try context.save()

        let tasks = try context.fetch(
            FetchDescriptor<TaskItem>(
                sortBy: [SortDescriptor(\.creationDate, order: .reverse)]
            )
        )
        XCTAssertEqual(tasks.map(\.title), ["Plan the week", "Review notes"])
        XCTAssertEqual(
            TaskListViewModel().notesText(for: try XCTUnwrap(tasks.last)),
            "Skim the backlog"
        )
    }

    func test_presentingEditTask_selectsThatTaskForEditing() {
        let listViewModel = TaskListViewModel()
        let task = TaskItem(title: "Plan the week")

        XCTAssertNil(listViewModel.taskBeingEdited)

        listViewModel.presentEditTask(task)

        XCTAssertTrue(listViewModel.taskBeingEdited === task)
    }

    private func makeInMemoryContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: TaskItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        return ModelContext(container)
    }
}
