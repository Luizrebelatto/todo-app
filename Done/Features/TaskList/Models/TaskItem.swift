import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var identifier: UUID
    var title: String
    var notes: String?
    var creationDate: Date
    var dueDate: Date?
    var isCompleted: Bool
    var completionDate: Date?

    init(
        identifier: UUID = UUID(),
        title: String,
        notes: String? = nil,
        creationDate: Date = Date(),
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        completionDate: Date? = nil
    ) {
        self.identifier = identifier
        self.title = title
        self.notes = notes
        self.creationDate = creationDate
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.completionDate = completionDate
    }
}
