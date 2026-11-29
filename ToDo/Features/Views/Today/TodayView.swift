import SwiftUI



struct TodayView: View {
    
    // MARK: Properies
    
    @EnvironmentObject var viewModel: ItemViewModel
    @State private var selectedFilter: TaskFilter = .all

    private var filteredTasks: [ItemModel] {
        viewModel.listItems
            .filter { item in
                (!item.taskIsCompleted) && (selectedFilter == .all || item.taskList.rawValue == selectedFilter.rawValue)
            }
            .sorted { $0.taskDueDate < $1.taskDueDate }
    }

    private var completedTaskCount: Int {
        filteredTasks.filter { $0.taskIsCompleted }.count
    }
    
    // MARK: Body
    
    var body: some View {
            VStack() {
                HeaderView(leadingViewText: "Today", isIcon: true)

                Spacer(minLength: 24)

                ProgressCard(
                    completedCount: completedTaskCount,
                    totalCount: filteredTasks.count
                )

                Spacer(minLength: 24)
                
                HeaderView(leadingViewText: "Your tasks", trailingViewText: "\(filteredTasks.count)")

                Spacer(minLength: 14)

                TaskFilterPicker(selection: $selectedFilter)

                Spacer(minLength: 14)

                List {
                    if filteredTasks.isEmpty {
                        Text("No task yet!")
                    } else {
                        ForEach(filteredTasks) { item in
                            NavigationLink {
                                TaskDetailsView(task: item)
                            } label: {
                                ListItemRow(item: item)
                            }
                            .buttonStyle(.plain)
                            .navigationLinkIndicatorVisibility(.hidden)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(
                                EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0)
                            )
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    Task {
                                        await viewModel.deleteTask(item)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
    }
}

#Preview {
    NavigationView {
        TodayView()
    }
    .environmentObject(ItemViewModel())
}
