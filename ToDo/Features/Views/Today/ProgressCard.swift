import SwiftUI

struct ProgressCard: View {
    
    let completedCount: Int
    let totalCount: Int
    
    private var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Make room for what matters")
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(AppColors.textPrimary)
            
            Text("A little progress, every day.")
                .font(.subheadline)
                .foregroundStyle(AppColors.textProgressSecondary)
            
            HStack {
                Text("\(completedCount) of \(totalCount) complete")
                    .foregroundStyle(AppColors.textProgress)
                
                Spacer(minLength: 20)
                
                ProgressView(value: progress)
                    .tint(AppColors.textProgress)
            }
        }
        .padding()
        .background(AppColors.surfaceProgress, in: RoundedRectangle(cornerRadius: 24))
    }
}

#Preview {
    ProgressCard(completedCount: 2, totalCount: 8)
}
