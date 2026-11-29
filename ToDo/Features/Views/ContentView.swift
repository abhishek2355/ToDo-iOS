import SwiftUI

struct ContentView: View {
    
    private enum AppTab: Hashable {
        case today
        case upcoming
        case completed
        case add
    }
    
    @EnvironmentObject private var viewModel: ItemViewModel
    @State private var selectedTab: AppTab = .today
    
    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Today", systemImage: "house", value: .today) {
                NavigationStack {
                    TodayView()
                }
            }
            Tab("Upcoming", systemImage: "calendar", value: .upcoming) {
                NavigationStack {
                    UpcomingView()
                }
            }
            Tab("Completed", systemImage: "doc.text", value: .completed) {
                NavigationStack {
                    ListView()
                }
            }
            Tab("Add", systemImage: "plus", value: .add) {
                NavigationStack {
                    AddView {
                        selectedTab = .today
                    }
                }
            }
        }
        .task {
            viewModel.fetchTasks()
        }
    }
}

#Preview {
    ContentView()
}
