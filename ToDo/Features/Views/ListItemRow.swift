import SwiftUI

struct ListItemRow: View {
    
    let item: ItemModel
    private var isDueWithinTwoDays: Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let dueDay = calendar.startOfDay(for: item.taskDueDate)
        guard let daysUntilDue = calendar.dateComponents([.day], from: today, to: dueDay).day else {
            return false
        }
        return (0..<2).contains(daysUntilDue)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: item.taskIsCompleted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(item.taskIsCompleted ? .green : .red)
                .frame(width: 22, height: 22)
            
            VStack(alignment: .leading) {
                Text(item.taskTitle)
                    .font(.title3)
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)
                
                HStack {
                    Image(systemName: "clock")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(
                            (!item.taskIsCompleted && isDueWithinTwoDays)
                            ? AppColors.actionAccent : AppColors.textSecondary)
                    
                    Text(item.taskDueDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(
                            (!item.taskIsCompleted && isDueWithinTwoDays)
                            ? AppColors.actionAccent : AppColors.textSecondary)
                    
                    Spacer()
                    
                    Text(item.taskList.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
        .padding()
        .background(AppColors.surfaceCard, in: RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    ListItemRow(
        item: ItemModel(
            id: UUID().uuidString, taskTitle: "Demo Task", taskDescription: "Demo Description",
            taskDueDate: Date.now, taskList: .personal, taskPriority: .high, taskIsCompleted: true))
}
