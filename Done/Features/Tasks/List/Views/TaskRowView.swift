import SwiftUI

struct TaskRowView: View {
    let title: String
    let notes: String?
    let isCompleted: Bool
    let completionStatusText: String
    let accessibilityIdentifier: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DoneSpacing.medium) {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isCompleted ? DoneColors.accent : DoneColors.secondaryText)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: DoneSpacing.extraSmall) {
                Text(title)
                    .font(DoneTypography.rowTitle)
                    .foregroundStyle(DoneColors.primaryText)

                if let notes {
                    Text(notes)
                        .font(DoneTypography.body)
                        .foregroundStyle(DoneColors.secondaryText)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, DoneSpacing.extraSmall)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(completionStatusText)
        .accessibilityIdentifier(accessibilityIdentifier)
    }

    private var accessibilityLabel: String {
        guard let notes else {
            return title
        }

        return "\(title), \(notes)"
    }
}

#Preview("Incomplete task") {
    List {
        TaskRowView(
            title: "Plan the week",
            notes: "Choose the three most important tasks",
            isCompleted: false,
            completionStatusText: "Not completed",
            accessibilityIdentifier: "taskList.row.preview"
        )
    }
}

#Preview("Completed task") {
    List {
        TaskRowView(
            title: "Review project notes",
            notes: nil,
            isCompleted: true,
            completionStatusText: "Completed",
            accessibilityIdentifier: "taskList.row.preview"
        )
    }
}
