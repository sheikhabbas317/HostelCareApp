import SwiftUI

struct ComplaintCardView: View {
    let complaint: Complaint
    let showUserInfo: Bool
    
    init(complaint: Complaint, showUserInfo: Bool = false) {
        self.complaint = complaint
        self.showUserInfo = showUserInfo
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            // Header
            HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                // Category Icon Badge
                ZStack {
                    Circle()
                        .fill(complaint.status.color.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: complaint.category.icon)
                        .font(.system(size: 20))
                        .foregroundColor(complaint.status.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(complaint.title)
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(.uiTextPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: AppTheme.Spacing.sm) {
                        HStack(spacing: 4) {
                            Image(systemName: complaint.category.icon)
                                .font(.system(size: 10))
                            Text(complaint.category.rawValue)
                                .font(AppTheme.Fonts.caption2)
                        }
                        .foregroundColor(.brandPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.brandPrimary.opacity(0.1))
                        .cornerRadius(AppTheme.cornerRadiusSmall)
                        
                        if complaint.isAnonymous && showUserInfo {
                            HStack(spacing: 4) {
                                Image(systemName: "eye.slash.fill")
                                    .font(.system(size: 10))
                                Text("Anonymous")
                                    .font(AppTheme.Fonts.caption2)
                            }
                            .foregroundColor(.uiTextSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.uiTextSecondary.opacity(0.1))
                            .cornerRadius(AppTheme.cornerRadiusSmall)
                        }
                    }
                }
                
                Spacer()
                
                StatusBadge(status: complaint.status)
            }
            
            Divider()
                .background(Color.uiBorder.opacity(0.5))
            
            // Description
            Text(complaint.description)
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            
            // Footer
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.uiTextSecondary.opacity(0.7))
                    Text(complaint.timestamp.timeAgoDisplay())
                        .font(AppTheme.Fonts.caption2)
                        .foregroundColor(.uiTextSecondary)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                        .foregroundColor(.uiTextSecondary.opacity(0.7))
                    Text(complaint.timestamp.formattedDateShort())
                        .font(AppTheme.Fonts.caption2)
                        .foregroundColor(.uiTextSecondary)
                }
            }
        }
        .padding(AppTheme.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.medium, radius: 10, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(complaint.status.color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct ComplaintCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            ComplaintCardView(
                complaint: Complaint(
                    category: .maintenance,
                    title: "Broken Window",
                    description: "The window in room 101 has a large crack and needs immediate replacement.",
                    userID: "user123",
                    status: .inProgress
                )
            )
            
            ComplaintCardView(
                complaint: Complaint(
                    category: .cleanliness,
                    title: "Common Area Needs Cleaning",
                    description: "The common area on the ground floor is very dirty.",
                    userID: "user123",
                    isAnonymous: true,
                    status: .submitted
                ),
                showUserInfo: true
            )
        }
        .padding()
        .background(Color.uiBackground)
    }
}

