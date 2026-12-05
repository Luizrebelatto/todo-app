import SwiftUI

struct TaskListEmptyState: View {
    let title: String
    let message: String
    let accessibilityIdentifier: String

    var body: some View {
        VStack(spacing: DoneSpacing.medium) {
            Image(systemName: "checkmark.circle")
                .font(DoneTypography.emptyStateSymbol)
                .foregroundStyle(DoneColors.accent)
                .accessibilityHidden(true)

            VStack(spacing: DoneSpacing.small) {
                Text(title)
                    .font(DoneTypography.rowTitle)
                    .foregroundStyle(DoneColors.primaryText)

                Text(message)
                    .font(DoneTypography.body)
                    .foregroundStyle(DoneColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DoneSpacing.extraLarge)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}
