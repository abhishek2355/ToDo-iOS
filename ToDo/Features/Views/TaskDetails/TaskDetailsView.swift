import SwiftUI

struct AdditionalDetails: Identifiable {
    let iconName: String
    let itemName: String
    let value: String
    
    var id: String { itemName }
}

struct TaskDetailsView: View {
    @EnvironmentObject var viewModel: ItemViewModel
    let task: ItemModel
    
    @State private var isCompleted: Bool
    
    init(task: ItemModel) {
        self.task = task
        _isCompleted = State(initialValue: task.taskIsCompleted)
    }
    
    private var additionalDetails: [AdditionalDetails] {
        [
            AdditionalDetails(
                iconName: "calendar",
                itemName: "Due date",
                value: task.taskDueDate.formatted(
                    .dateTime.weekday(.abbreviated).month(.abbreviated).day()
                )
            ),
            AdditionalDetails(
                iconName: "flag",
                itemName: "Priority",
                value: task.taskPriority.rawValue
            ),
            AdditionalDetails(
                iconName: "list.bullet",
                itemName: "List",
                value: task.taskList.rawValue
            ),
            AdditionalDetails(
                iconName: "checkmark.circle",
                itemName: "Status",
                value: isCompleted ? "Completed" : "In progress"
            ),
        ]
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(task.taskList.rawValue.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppColors.controlTrack, in: Capsule())
                
                VStack(alignment: .leading, spacing: 10) {
                    Text(task.taskTitle)
                        .font(.largeTitle.bold())
                        .foregroundStyle(AppColors.textPrimary)
                    
                    Text(task.taskDescription)
                        .font(.body)
                        .foregroundStyle(AppColors.textSecondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Additional details")
                        .font(.title3.bold())
                        .foregroundStyle(AppColors.textPrimary)
                        .padding(.bottom, 8)
                    
                    ForEach(additionalDetails) { detail in
                        HStack(spacing: 12) {
                            Image(systemName: detail.iconName)
                                .frame(width: 22)
                                .foregroundStyle(AppColors.textSecondary)
                            
                            Text(detail.itemName)
                                .foregroundStyle(AppColors.textPrimary)
                            
                            Spacer()
                            
                            Text(detail.value)
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        .padding(.vertical, 12)
                        
                        if detail.id != additionalDetails.last?.id {
                            Divider()
                        }
                    }
                }
                .padding()
                .background(
                    AppColors.surfaceCard,
                    in: RoundedRectangle(cornerRadius: 16)
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(AppColors.background)
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                withAnimation {
                    isCompleted = true
                }
                Task {
                    await viewModel.setTaskCompleted(itemID: task.id, isCompleted: isCompleted)
                }
            } label: {
                HStack(spacing: 8) {
                    Image(
                        systemName: isCompleted
                        ? "checkmark.circle.fill"
                        : "checkmark.circle")
                    Text(isCompleted ? "Completed" : "Mark Complete")
                }
                .font(.headline)
                .foregroundStyle(AppColors.textOnPrimary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    AppColors.actionPrimary,
                    in: RoundedRectangle(cornerRadius: 14)
                )
            }
            .buttonStyle(.plain)
            .disabled(isCompleted)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
    }
}

#Preview {
    NavigationView {
        TaskDetailsView(
            task: ItemModel(
                id: UUID().uuidString,
                taskTitle: "This is demo task title",
                taskDescription: "This is demo task description",
                taskDueDate: Date.now,
                taskList: .personal,
                taskPriority: .high,
                taskIsCompleted: false
            )
        )
    }
}
