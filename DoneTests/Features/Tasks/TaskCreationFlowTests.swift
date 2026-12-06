import Foundation
import SwiftData
import XCTest
#if SWIFT_PACKAGE
@testable import DoneModel
#else
@testable import Done
#endif

@MainActor
final class TaskCreationFlowTests: XCTestCase {
    func test_savingCreatedTask_placesItFirstInTheListOrdering() throws {
        let context = try makeInMemoryContext()
        let listViewModel = TaskListViewModel()

        context.insert(
            TaskItem(
                title: "Review project notes",
                creationDate: Date(timeIntervalSince1970: 1_735_603_200)
            )
        )
        try context.save()

        let createViewModel = CreateTaskViewModel(
            title: "  Plan the week  ",
            notes: "  Pick priorities  "
        )
        context.insert(try XCTUnwrap(createViewModel.makeTask()))
        try context.save()

        let tasks = try context.fetch(listOrderDescriptor())

        XCTAssertEqual(tasks.count, 2)
        XCTAssertEqual(tasks.map(\.title), ["Plan the week", "Review project notes"])
        XCTAssertEqual(
            listViewModel.notesText(for: try XCTUnwrap(tasks.first)),
            "Pick priorities"
        )
    }

    func test_invalidTaskCreation_leavesTheListUnchanged() throws {
        let context = try makeInMemoryContext()
        let createViewModel = CreateTaskViewModel(title: "   ")

        XCTAssertNil(createViewModel.makeTask())
        XCTAssertTrue(try context.fetch(listOrderDescriptor()).isEmpty)
    }

    func test_savedTask_survivesStoreReopen() throws {
        let storeDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: storeDirectory,
            withIntermediateDirectories: true
        )
        addTeardownBlock {
            try? FileManager.default.removeItem(at: storeDirectory)
        }

        let configuration = ModelConfiguration(
            url: storeDirectory.appendingPathComponent("Done.store")
        )

        try withExtendedLifetime(
            try ModelContainer(for: TaskItem.self, configurations: configuration)
        ) { container in
            let context = ModelContext(container)
            let createViewModel = CreateTaskViewModel(
                title: "Plan the week",
                notes: "Pick priorities"
            )

            context.insert(try XCTUnwrap(createViewModel.makeTask()))
            try context.save()
        }

        let reopenedContainer = try ModelContainer(
            for: TaskItem.self,
            configurations: configuration
        )
        let reopenedTasks = try ModelContext(reopenedContainer)
            .fetch(listOrderDescriptor())

        XCTAssertEqual(reopenedTasks.count, 1)
        XCTAssertEqual(reopenedTasks.first?.title, "Plan the week")
        XCTAssertEqual(reopenedTasks.first?.notes, "Pick priorities")
    }

    private func makeInMemoryContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: TaskItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        return ModelContext(container)
    }

    private func listOrderDescriptor() -> FetchDescriptor<TaskItem> {
        FetchDescriptor<TaskItem>(
            sortBy: [SortDescriptor(\.creationDate, order: .reverse)]
        )
    }
}
