import SwiftUI

struct TaskListRow: View {
    let task: TaskItem
    let dueDateText: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DoneSpacing.medium) {
            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(task.isCompleted ? DoneColors.accent : DoneColors.secondaryText)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: DoneSpacing.extraSmall) {
                Text(task.title)
                    .font(DoneTypography.rowTitle)
                    .foregroundStyle(DoneColors.primaryText)

                if let notes = task.notes, !notes.isEmpty {
                    Text(notes)
                        .font(DoneTypography.body)
                        .foregroundStyle(DoneColors.secondaryText)
                        .lineLimit(2)
                }

                if let dueDateText {
                    Text(dueDateText)
                        .font(DoneTypography.metadata)
                        .foregroundStyle(DoneColors.secondaryText)
                }
            }
        }
        .padding(.vertical, DoneSpacing.extraSmall)
        .accessibilityElement(children: .combine)
    }
}
