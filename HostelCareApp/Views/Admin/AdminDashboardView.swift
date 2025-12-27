import SwiftUI

struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminDashboardViewModel()
    @StateObject private var authService = AuthService.shared
    
    var isAdminOnly: Bool {
        authService.currentUser?.role == .admin
    }
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                    // Header
                    headerSection
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.md)
                    
                    // Stats Grid
                    statsGrid
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Resolution Rate Card
                    resolutionRateCard
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Manager List Section (Admin Only)
                    if isAdminOnly {
                        managerListSection
                            .padding(.horizontal, AppTheme.padding)
                    }
                    
                    // Recent Complaints
                    recentComplaintsSection
                        .padding(.horizontal, AppTheme.padding)
                }
                .padding(.bottom, AppTheme.paddingLarge)
            }
        }
        .navigationTitle("Admin Dashboard")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.loadDashboardData()
        }
        .refreshable {
            viewModel.loadDashboardData()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Welcome back,")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
            
            Text(authService.currentUser?.fullName ?? "Admin")
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(.uiTextPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Stats Grid
    private var statsGrid: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack(spacing: AppTheme.Spacing.md) {
                StatCardView(
                    title: "Total",
                    value: "\(viewModel.totalComplaints)",
                    icon: "list.bullet.rectangle",
                    color: .brandPrimary,
                    gradient: AppTheme.Gradients.primaryGradient
                )
                
                StatCardView(
                    title: "Pending",
                    value: "\(viewModel.pendingComplaints)",
                    icon: "clock.fill",
                    color: .statusWarning,
                    gradient: LinearGradient(
                        colors: [.statusWarning, .statusWarning.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            
            HStack(spacing: AppTheme.Spacing.md) {
                StatCardView(
                    title: "In Progress",
                    value: "\(viewModel.inProgressComplaints)",
                    icon: "arrow.triangle.2.circlepath",
                    color: .statusInfo,
                    gradient: LinearGradient(
                        colors: [.statusInfo, .statusInfo.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                StatCardView(
                    title: "Resolved",
                    value: "\(viewModel.resolvedComplaints)",
                    icon: "checkmark.circle.fill",
                    color: .statusSuccess,
                    gradient: AppTheme.Gradients.successGradient
                )
            }
        }
    }
    
    // MARK: - Resolution Rate Card
    private var resolutionRateCard: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Resolution Rate")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(.uiTextPrimary)
                
                Spacer()
                
                Text("\(Int(viewModel.resolutionRate))%")
                    .font(AppTheme.Fonts.title)
                    .foregroundColor(.statusSuccess)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.uiBorder.opacity(0.3))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AppTheme.Gradients.successGradient)
                        .frame(width: geometry.size.width * CGFloat(viewModel.resolutionRate / 100), height: 12)
                }
            }
            .frame(height: 12)
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Manager List Section
    private var managerListSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Managers")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(.uiTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: ManagerListView()) {
                    Text("View All")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.brandPrimary)
                }
            }
            
            NavigationLink(destination: ManagerListView()) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.brandPrimary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Manager List")
                            .font(AppTheme.Fonts.bodyBold)
                            .foregroundColor(.uiTextPrimary)
                        
                        Text("View all managers and their performance")
                            .font(AppTheme.Fonts.caption)
                            .foregroundColor(.uiTextSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.uiTextSecondary)
                }
                .padding(AppTheme.padding)
                .background(Color.uiSurface)
                .cornerRadius(AppTheme.cornerRadius)
                .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Recent Complaints Section
    private var recentComplaintsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Recent Complaints")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(.uiTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: AdminComplaintListView()) {
                    Text("View All")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.brandPrimary)
                }
            }
            
            if viewModel.recentComplaints.isEmpty {
                Text("No recent complaints")
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(.uiTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.paddingLarge)
                    .background(Color.uiSurface)
                    .cornerRadius(AppTheme.cornerRadius)
            } else {
                VStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(viewModel.recentComplaints) { complaint in
                        NavigationLink(destination: AdminComplaintDetailView(complaintID: complaint.id)) {
                            ComplaintCardView(complaint: complaint, showUserInfo: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }
}

// MARK: - Stat Card View
struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let gradient: LinearGradient
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            Text(value)
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(.white)
            
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(AppTheme.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(gradient)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct AdminDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            AdminDashboardView()
        }
    }
}

