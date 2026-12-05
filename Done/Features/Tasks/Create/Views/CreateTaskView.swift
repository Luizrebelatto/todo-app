import SwiftData
import SwiftUI

@MainActor
struct CreateTaskView: View {
    private enum Field: Hashable {
        case title
        case notes
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel: CreateTaskViewModel
    @FocusState private var focusedField: Field?
    @State private var isShowingSaveError = false

    init() {
        _viewModel = StateObject(wrappedValue: CreateTaskViewModel())
    }

    init(viewModel: CreateTaskViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: DoneSpacing.small) {
                    Text(viewModel.titleLabel)
                        .font(DoneTypography.rowTitle)
                        .foregroundStyle(DoneColors.primaryText)

                    TextField(
                        viewModel.titlePlaceholder,
                        text: $viewModel.title
                    )
                    .focused($focusedField, equals: .title)
                    .submitLabel(.done)
                    .textInputAutocapitalization(.sentences)
                    .onSubmit(saveTask)
                    .accessibilityIdentifier("createTask.titleField")

                    if viewModel.shouldShowTitleValidation {
                        Text(viewModel.titleValidationMessage)
                            .font(DoneTypography.metadata)
                            .foregroundStyle(DoneColors.secondaryText)
                            .accessibilityIdentifier(
                                "createTask.titleValidationMessage"
                            )
                    }
                }
                .padding(.vertical, DoneSpacing.extraSmall)

                VStack(alignment: .leading, spacing: DoneSpacing.small) {
                    Text(viewModel.notesLabel)
                        .font(DoneTypography.rowTitle)
                        .foregroundStyle(DoneColors.primaryText)

                    TextField(
                        viewModel.notesPlaceholder,
                        text: $viewModel.notes,
                        axis: .vertical
                    )
                    .focused($focusedField, equals: .notes)
                    .lineLimit(3...6)
                    .textInputAutocapitalization(.sentences)
                    .accessibilityIdentifier("createTask.notesField")
                }
                .padding(.vertical, DoneSpacing.extraSmall)
            }
            .listRowBackground(DoneColors.surface)
        }
        .accessibilityIdentifier("createTask.form")
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(DoneColors.canvas)
        .navigationTitle(viewModel.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) {
                    dismiss()
                }
                .accessibilityIdentifier("createTask.cancelButton")
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: saveTask)
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("createTask.saveButton")
            }
        }
        .tint(DoneColors.accent)
        .alert("Unable to Save Task", isPresented: $isShowingSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The task couldn't be saved. Try again.")
        }
        .onAppear {
            focusedField = .title
        }
    }

    private func saveTask() {
        guard let task = viewModel.makeTask() else {
            focusedField = .title
            return
        }

        modelContext.insert(task)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.delete(task)
            isShowingSaveError = true
        }
    }
}

#Preview("Create Task — Light") {
    NavigationStack {
        CreateTaskView()
    }
    .modelContainer(for: TaskItem.self, inMemory: true)
    .preferredColorScheme(.light)
}

#Preview("Create Task — Dark") {
    NavigationStack {
        CreateTaskView()
    }
    .modelContainer(for: TaskItem.self, inMemory: true)
    .preferredColorScheme(.dark)
}
