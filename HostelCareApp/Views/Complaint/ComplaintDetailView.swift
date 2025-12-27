import SwiftUI

struct ComplaintDetailView: View {
    let complaintID: String
    @StateObject private var viewModel = ComplaintDetailViewModel()
    @State private var showingStatusPicker = false
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            if viewModel.isLoading && viewModel.complaint == nil {
                ProgressView()
                    .scaleEffect(1.5)
            } else if let complaint = viewModel.complaint {
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Status Card
                        statusCard(complaint: complaint)
                            .padding(.horizontal, AppTheme.padding)
                            .padding(.top, AppTheme.Spacing.md)
                        
                        // Complaint Details Card
                        detailsCard(complaint: complaint)
                            .padding(.horizontal, AppTheme.padding)
                        
                        // Timeline
                        timelineCard(complaint: complaint)
                            .padding(.horizontal, AppTheme.padding)
                        
                        // Admin Actions
                        if viewModel.canUpdateStatus {
                            adminActionsCard(complaint: complaint)
                                .padding(.horizontal, AppTheme.padding)
                        }
                    }
                    .padding(.bottom, AppTheme.paddingLarge)
                }
            } else {
                VStack(spacing: AppTheme.Spacing.lg) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.statusError)
                    
                    Text("Complaint Not Found")
                        .font(AppTheme.Fonts.title)
                        .foregroundColor(.uiTextPrimary)
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(.uiTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadComplaint(id: complaintID)
        }
        .actionSheet(isPresented: $showingStatusPicker) {
            ActionSheet(
                title: Text("Update Status"),
                buttons: ComplaintStatus.allCases.map { status in
                    .default(Text(status.rawValue)) {
                        viewModel.updateStatus(status)
                    }
                } + [.cancel()]
            )
        }
    }
    
    // MARK: - Status Card
    private func statusCard(complaint: Complaint) -> some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Status")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.uiTextSecondary)
                    
                    StatusBadge(status: complaint.status)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Category")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.uiTextSecondary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: complaint.category.icon)
                            .font(.system(size: 12))
                        Text(complaint.category.rawValue)
                            .font(AppTheme.Fonts.caption)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.brandPrimary.opacity(0.1))
                    .foregroundColor(.brandPrimary)
                    .cornerRadius(AppTheme.cornerRadiusSmall)
                }
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Submitted")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.uiTextSecondary)
                    
                    Text(complaint.timestamp.formattedDate())
                        .font(AppTheme.Fonts.bodyBold)
                        .foregroundColor(.uiTextPrimary)
                }
                
                Spacer()
                
                Text(complaint.timestamp.timeAgoDisplay())
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(.uiTextSecondary)
            }
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Details Card
    private func detailsCard(complaint: Complaint) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Details")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
            
            Text(complaint.title)
                .font(AppTheme.Fonts.title2)
                .foregroundColor(.uiTextPrimary)
            
            Text(complaint.description)
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
            
            if complaint.isAnonymous {
                HStack(spacing: 6) {
                    Image(systemName: "eye.slash.fill")
                        .font(.system(size: 12))
                    Text("Submitted Anonymously")
                        .font(AppTheme.Fonts.caption)
                }
                .foregroundColor(.uiTextSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.uiTextSecondary.opacity(0.1))
                .cornerRadius(AppTheme.cornerRadiusSmall)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Timeline Card
    private func timelineCard(complaint: Complaint) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Status Timeline")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                TimelineItem(
                    status: .submitted,
                    date: complaint.timestamp,
                    isActive: true,
                    isCompleted: true
                )
                
                TimelineItem(
                    status: .underReview,
                    date: complaint.status.rawValue == "Under Review" ? Date() : nil,
                    isActive: complaint.status == .underReview,
                    isCompleted: complaint.status != .submitted
                )
                
                TimelineItem(
                    status: .assigned,
                    date: complaint.status == .assigned || complaint.status == .inProgress || complaint.status == .resolved ? Date().addingTimeInterval(-86400) : nil,
                    isActive: complaint.status == .assigned,
                    isCompleted: complaint.status == .inProgress || complaint.status == .resolved
                )
                
                TimelineItem(
                    status: .inProgress,
                    date: complaint.status == .inProgress || complaint.status == .resolved ? Date().addingTimeInterval(-43200) : nil,
                    isActive: complaint.status == .inProgress,
                    isCompleted: complaint.status == .resolved
                )
                
                TimelineItem(
                    status: .resolved,
                    date: complaint.status == .resolved ? Date() : nil,
                    isActive: complaint.status == .resolved,
                    isCompleted: false
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Admin Actions Card
    private func adminActionsCard(complaint: Complaint) -> some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Text("Admin Actions")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: {
                showingStatusPicker = true
            }) {
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                    Text("Update Status")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                }
                .font(AppTheme.Fonts.bodyBold)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppTheme.Gradients.primaryGradient)
                .cornerRadius(AppTheme.cornerRadius)
            }
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
}

// MARK: - Timeline Item
struct TimelineItem: View {
    let status: ComplaintStatus
    let date: Date?
    let isActive: Bool
    let isCompleted: Bool
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(isCompleted ? status.color : (isActive ? status.color : Color.gray.opacity(0.3)))
                    .frame(width: 32, height: 32)
                
                Image(systemName: isCompleted ? "checkmark" : status.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isCompleted || isActive ? .white : .gray)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(status.rawValue)
                    .font(isActive ? AppTheme.Fonts.bodyBold : AppTheme.Fonts.body)
                    .foregroundColor(isActive ? .uiTextPrimary : .uiTextSecondary)
                
                if let date = date {
                    Text(date.formattedDateShort())
                        .font(AppTheme.Fonts.caption2)
                        .foregroundColor(.uiTextSecondary)
                }
            }
            
            Spacer()
        }
    }
}

struct ComplaintDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ComplaintDetailView(complaintID: "test")
        }
    }
}

