import SwiftUI

struct UpcomingView: View {
    @EnvironmentObject private var viewModel: ItemViewModel
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)
    
    private var calendar: Calendar { .current }
    
    private var weekDates: [Date] {
        let start =
        calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start
        ?? calendar.startOfDay(for: selectedDate)
        
        return (0..<7).compactMap {
            calendar.date(byAdding: .day, value: $0, to: start)
        }
    }
    
    private var selectedDayTasks: [ItemModel] {
        viewModel.listItems
            .filter {
                !$0.taskIsCompleted && calendar.isDate($0.taskDueDate, inSameDayAs: selectedDate)
            }
            .sorted { $0.taskDueDate < $1.taskDueDate }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("A LITTLE PLANNING GOES A LONG WAY")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    
                    HStack {
                        Text("Upcoming")
                            .font(.largeTitle.bold())
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Spacer()
                        
                        Button {
                        } label: {
                            Image(systemName: "magnifyingglass")
                                .font(.title3)
                                .foregroundStyle(AppColors.textPrimary)
                                .frame(width: 56, height: 56)
                                .background(AppColors.controlTrack, in: Circle())
                        }
                        .accessibilityLabel("Search tasks")
                    }
                }
                
                HStack {
                    Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.textPrimary)
                    
                    Spacer()
                    
                    Button {
                        moveWeek(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    
                    Button {
                        moveWeek(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                .font(.title3)
                .foregroundStyle(AppColors.textSecondary)
                
                HStack(spacing: 0) {
                    ForEach(weekDates, id: \.self) { date in
                        dayButton(for: date)
                    }
                }
                .padding(8)
                .background(
                    AppColors.controlTrack,
                    in: RoundedRectangle(cornerRadius: 22)
                )
                
                HStack {
                    Text(sectionTitle(for: selectedDate))
                        .font(.title3.bold())
                        .foregroundStyle(AppColors.textPrimary)
                    
                    Spacer()
                    
                    Text("\(selectedDayTasks.count) tasks")
                        .foregroundStyle(AppColors.textSecondary)
                }
                
                if selectedDayTasks.isEmpty {
                    Text("No tasks for this day.")
                        .foregroundStyle(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            AppColors.surfaceCard,
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(selectedDayTasks) { task in
                            NavigationLink {
                                TaskDetailsView(task: task)
                            } label: {
                                taskRow(task)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                Text("You’re making space for a calmer week.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .background(AppColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private func dayButton(for date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        
        return Button {
            selectedDate = calendar.startOfDay(for: date)
        } label: {
            VStack(spacing: 8) {
                Text(date.formatted(.dateTime.weekday(.narrow)))
                    .font(.caption)
                    .foregroundStyle(
                        isSelected ? AppColors.textOnPrimary : AppColors.textSecondary
                    )
                
                Text(date.formatted(.dateTime.day()))
                    .font(.headline)
                    .foregroundStyle(
                        isSelected ? AppColors.textOnPrimary : AppColors.textPrimary
                    )
                
                Circle()
                    .fill(hasTasks(on: date) ? AppColors.actionAccent : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(AppColors.actionPrimary)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private func taskRow(_ task: ItemModel) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "circle")
                .font(.title2)
                .foregroundStyle(AppColors.textSecondary)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(task.taskTitle)
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                
                Text("Anytime · \(task.taskList.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
            }
            
            Spacer()
            
            Capsule()
                .fill(
                    task.taskList.rawValue == ListPicker.work.rawValue
                    ? AppColors.textProgressSecondary
                    : AppColors.textProgress
                )
                .frame(width: 4, height: 42)
        }
        .padding(18)
        .background(AppColors.surfaceCard, in: RoundedRectangle(cornerRadius: 20))
    }
    
    private func hasTasks(on date: Date) -> Bool {
        viewModel.listItems.contains {
            !$0.taskIsCompleted && calendar.isDate($0.taskDueDate, inSameDayAs: date)
        }
    }
    
    private func moveWeek(by amount: Int) {
        guard
            let newDate = calendar.date(
                byAdding: .day,
                value: amount * 7,
                to: selectedDate
            )
                else { return }
        
        selectedDate = newDate
    }
    
    private func sectionTitle(for date: Date) -> String {
        let formattedDate = date.formatted(.dateTime.month(.abbreviated).day())
        
        if calendar.isDateInToday(date) {
            return "Today, \(formattedDate)"
        }
        if calendar.isDateInTomorrow(date) {
            return "Tomorrow, \(formattedDate)"
        }
        
        return date.formatted(
            .dateTime.weekday(.wide).month(.abbreviated).day()
        )
    }
}

#Preview {
    NavigationStack {
        UpcomingView()
    }
    .environmentObject(ItemViewModel())
}
