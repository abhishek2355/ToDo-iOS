import SwiftUI

struct AddView: View {
    let onTaskSaved: () -> Void

    @EnvironmentObject var viewModel: ItemViewModel
    @EnvironmentObject private var snackbarManager: SnackbarManager

    @State private var taskTitle = ""
    @State private var taskDescription = ""
    @State private var dueData = Date.now
    @State private var selectedList = ListPicker.none
    @State private var selectedPriority = TaskPriority.low
    @State private var isTaskCreating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading) {
                Text("Plan your tasks")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(AppColors.textPrimary)
                
                Text("A little structure for a fresh start.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)

            Form {
                Section("Task Details") {
                    TextField("Title", text: $taskTitle)
                    TextField("Description", text: $taskDescription, axis: .vertical)
                }

                Section("Additional details") {
                    DatePicker("Due date", selection: $dueData, displayedComponents: .date)
                    Picker("List", selection: $selectedList) {
                        ForEach(ListPicker.allCases, id: \.self) { list in
                            Text(list.rawValue)
                        }
                    }
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                            Text(priority.rawValue)
                        }
                    }
                }

                Section {
                    HStack {
                        Button {
                            createTaskPressed()
                        } label: {
                            Group {
                                if isTaskCreating {
                                    ProgressView()
                                        .tint(AppColors.textOnPrimary)
                                } else {
                                    Text("Create Task")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                }
                            }
                            .foregroundStyle(AppColors.textOnPrimary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.actionPrimary, in: RoundedRectangle(cornerRadius: 12))
                            
                        }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }
                .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
            .background(AppColors.background)
        }
        .background(AppColors.background)
        .navigationTitle("Add Task")
        .navigationBarTitleDisplayMode(.inline)
    }

    func createTaskPressed() {
        let title = taskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let description = taskDescription.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !title.isEmpty, !description.isEmpty else {
            snackbarManager.show(
                title: "Title or description should not be empty",
                systemImage: "xmark.circle"
            )
            return
        }
        isTaskCreating = true

        Task {
            do {
                try await viewModel.addNewItem(
                    taskTitle: title,
                    taskDescription: description,
                    taskDueDate: dueData,
                    taskList: selectedList,
                    taskPriority: selectedPriority
                )

                snackbarManager.show(
                    title: "Task saved successfully",
                    systemImage: "checkmark.circle.fill"
                )

                resetForm()
                isTaskCreating = false
                onTaskSaved()
            } catch {
                isTaskCreating = false
            }
        }
    }

    func resetForm() {
        taskTitle = ""
        taskDescription = ""
        dueData = Date.now
        selectedList = .none
        selectedPriority = .low
    }
}

#Preview {
    NavigationStack {
        AddView(onTaskSaved: {})
    }
}
