import SwiftUI

struct StatusBadge: View {
    let status: ComplaintStatus
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: status.icon)
                .font(.system(size: 12, weight: .semibold))
            
            Text(status.rawValue)
                .font(AppTheme.Fonts.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(status.color.opacity(0.15))
        .foregroundColor(status.color)
        .cornerRadius(AppTheme.cornerRadiusSmall)
    }
}

struct StatusBadge_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            ForEach(ComplaintStatus.allCases, id: \.self) { status in
                StatusBadge(status: status)
            }
        }
        .padding()
        .background(Color.uiBackground)
    }
}

