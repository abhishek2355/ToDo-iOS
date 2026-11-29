import SwiftUI

enum TaskFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case work = "Work"
    case personal = "Personal"
    
    var id: String { rawValue }
}

struct TaskFilterPicker: View {
    
    @Binding var selection: TaskFilter
    
    var body: some View {
        HStack(alignment: .center) {
            ForEach(TaskFilter.allCases) { filter in
                Group {
                    Spacer()
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.system(size: 16, weight: selection == filter ? .semibold : .light))
                            .foregroundStyle(
                                selection == filter ? AppColors.textPrimary : AppColors.textSecondary
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background {
                                if selection == filter {
                                    RoundedRectangle(cornerRadius: 9)
                                        .fill(AppColors.surfaceCard)
                                }
                            }
                            .padding(.vertical, 3)
                    }
                    
                    Spacer()
                }
            }
        }
        .background(AppColors.controlTrack, in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    TaskFilterPicker(selection: .constant(.all))
}
