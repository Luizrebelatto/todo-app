import Foundation
import SwiftData
import XCTest
#if SWIFT_PACKAGE
@testable import DoneModel
#else
@testable import Done
#endif

final class TaskItemTests: XCTestCase {
    func test_initWithRequiredValues_usesExpectedDefaults() {
        let identifier = UUID()
        let creationDate = Date(timeIntervalSince1970: 1_735_689_600)

        let task = TaskItem(
            identifier: identifier,
            title: "Plan the week",
            creationDate: creationDate
        )

        XCTAssertEqual(task.identifier, identifier)
        XCTAssertEqual(task.title, "Plan the week")
        XCTAssertNil(task.notes)
        XCTAssertEqual(task.creationDate, creationDate)
        XCTAssertNil(task.dueDate)
        XCTAssertFalse(task.isCompleted)
        XCTAssertNil(task.completionDate)
    }

    func test_initWithAllValues_preservesOptionalAndCompletionData() {
        let dueDate = Date(timeIntervalSince1970: 1_736_208_000)
        let completionDate = Date(timeIntervalSince1970: 1_736_121_600)

        let task = TaskItem(
            title: "Send project update",
            notes: "Include the revised timeline",
            dueDate: dueDate,
            isCompleted: true,
            completionDate: completionDate
        )

        XCTAssertEqual(task.notes, "Include the revised timeline")
        XCTAssertEqual(task.dueDate, dueDate)
        XCTAssertTrue(task.isCompleted)
        XCTAssertEqual(task.completionDate, completionDate)
    }

    func test_inMemoryContainer_persistsAllTaskListContent() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: TaskItem.self,
            configurations: configuration
        )
        let context = ModelContext(container)
        let incompleteTask = TaskItem(
            title: "Review foundation",
            notes: "Check the model container"
        )
        let completedTask = TaskItem(
            title: "Sketch the list",
            isCompleted: true
        )

        context.insert(incompleteTask)
        context.insert(completedTask)
        try context.save()

        let persistedTasks = try context.fetch(FetchDescriptor<TaskItem>())

        XCTAssertEqual(persistedTasks.count, 2)
        XCTAssertTrue(persistedTasks.contains {
            $0.title == "Review foundation"
                && $0.notes == "Check the model container"
                && !$0.isCompleted
        })
        XCTAssertTrue(persistedTasks.contains {
            $0.title == "Sketch the list" && $0.isCompleted
        })
    }
}
