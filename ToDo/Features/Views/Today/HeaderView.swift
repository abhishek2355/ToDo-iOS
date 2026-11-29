import SwiftUI

struct HeaderView: View {
    
    let leadingViewText: String
    let isIcon: Bool
    let trailingViewText: String
    
    init(leadingViewText: String, isIcon: Bool = false, trailingViewText: String = "") {
        self.leadingViewText = leadingViewText
        self.isIcon = isIcon
        self.trailingViewText = trailingViewText
    }
    
    var body: some View {
        HStack {
            Text(leadingViewText)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(AppColors.textPrimary)
            
            Spacer()
            
            if isIcon {
                Button {
                    
                } label: {
                    Image(systemName: "magnifyingglass")
                        .frame(width: 44, height: 44)
                        .background(AppColors.controlTrack, in: Circle())
                }
                .buttonStyle(.plain)
            } else {
                Text(trailingViewText)
                    .font(.subheadline)
            }
        }
    }
}

#Preview {
    HeaderView(leadingViewText: "Today", isIcon: true)
    HeaderView(leadingViewText: "Your tasks", trailingViewText: "7 tasks")
}
