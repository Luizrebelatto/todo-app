import SwiftData
import SwiftUI

@main
struct DoneApp: App {
    private let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try Self.makeModelContainer()
        } catch {
            fatalError("Unable to configure Done's data store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TaskListView()
        }
        .modelContainer(modelContainer)
    }

    private static func makeModelContainer() throws -> ModelContainer {
        let schema = Schema([
            TaskItem.self
        ])
        let configuration = ModelConfiguration(schema: schema)

        return try ModelContainer(
            for: schema,
            configurations: [configuration]
        )
    }
}
