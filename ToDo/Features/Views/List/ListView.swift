//
//  ListView.swift
//  ToDo
//
//  Created by Abhishek Raut on 27/11/26.
//

import SwiftUI

struct ListView: View {
    @EnvironmentObject var viewModel: ItemViewModel
    
    private var completedCount: Int {
        viewModel.listItems.filter(\.taskIsCompleted).count
    }
    
    private var inProgressCount: Int {
        viewModel.listItems.count - completedCount
    }
    
    private var filteredTasks: [ItemModel] {
        viewModel.listItems
            .filter { item in
                item.taskIsCompleted
            }
            .sorted { $0.taskDueDate < $1.taskDueDate }
    }
    
    var body: some View {
        List {
            Section {
                HStack(spacing: 0) {
                    taskCount(value: completedCount, title: "Completed")
                    
                    Divider()
                        .frame(height: 44)
                    
                    taskCount(value: inProgressCount, title: "In progress")
                }
                .padding(.vertical, 12)
                .background(
                    AppColors.surfaceProgress,
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            
            Section("Completed tasks") {
                if filteredTasks.isEmpty {
                    Text("No completed tasks yet.")
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    ForEach(filteredTasks) { task in
                        NavigationLink {
                            TaskDetailsView(task: task)
                        } label: {
                            ListItemRow(item: task)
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
                                    await viewModel.deleteTask(task)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(AppColors.background)
        .navigationTitle("Completed Tasks")
    }
    
    private func taskCount(value: Int, title: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundStyle(AppColors.textPrimary)
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ListView()
        .environmentObject(ItemViewModel())
}
