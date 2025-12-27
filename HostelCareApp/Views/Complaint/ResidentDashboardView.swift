import SwiftUI
import Combine

struct ResidentDashboardView: View {
    @StateObject private var complaintListViewModel = ComplaintListViewModel()
    @StateObject private var authService = AuthService.shared
    @State private var showingSubmitComplaint = false
    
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
                    
                    // Quick Action Card
                    quickActionCard
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Stats Cards
                    statsSection
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Recent Complaints
                    recentComplaintsSection
                        .padding(.horizontal, AppTheme.padding)
                }
                .padding(.bottom, AppTheme.paddingLarge)
            }
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            complaintListViewModel.loadComplaints()
        }
        .refreshable {
            complaintListViewModel.loadComplaints()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ComplaintSubmitted"))) { _ in
            complaintListViewModel.loadComplaints()
        }
        .sheet(isPresented: $showingSubmitComplaint) {
            SubmitComplaintView()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Welcome back,")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
            
            Text(authService.currentUser?.fullName ?? "Resident")
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(.uiTextPrimary)
            
            if let location = authService.currentUser?.hostelLocation {
                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 14))
                    Text(location)
                        .font(AppTheme.Fonts.caption)
                }
                .foregroundColor(.uiTextSecondary)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Quick Action Card
    private var quickActionCard: some View {
        Button(action: {
            showingSubmitComplaint = true
        }) {
            HStack(spacing: AppTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Submit New Complaint")
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(.white)
                    
                    Text("Report an issue or concern")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            .padding(AppTheme.padding)
            .background(AppTheme.Gradients.primaryGradient)
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: Color.brandPrimary.opacity(0.3), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Your Complaints")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: AppTheme.Spacing.md) {
                DashboardStatCard(
                    title: "Total",
                    value: "\(complaintListViewModel.stats.total)",
                    icon: "list.bullet",
                    color: .brandPrimary
                )
                
                DashboardStatCard(
                    title: "Pending",
                    value: "\(complaintListViewModel.stats.submitted)",
                    icon: "clock",
                    color: .statusWarning
                )
                
                DashboardStatCard(
                    title: "In Progress",
                    value: "\(complaintListViewModel.stats.inProgress)",
                    icon: "arrow.triangle.2.circlepath",
                    color: .statusInfo
                )
                
                DashboardStatCard(
                    title: "Resolved",
                    value: "\(complaintListViewModel.stats.resolved)",
                    icon: "checkmark.circle",
                    color: .statusSuccess
                )
            }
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
                
                NavigationLink(destination: ComplaintListView()) {
                    Text("View All")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.brandPrimary)
                }
            }
            
            if complaintListViewModel.complaints.isEmpty {
                emptyStateView
            } else {
                VStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(Array(complaintListViewModel.complaints.prefix(3))) { complaint in
                        NavigationLink(destination: ComplaintDetailView(complaintID: complaint.id)) {
                            ComplaintCardView(complaint: complaint)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "tray")
                .font(.system(size: 50))
                .foregroundColor(.uiTextSecondary.opacity(0.5))
            
            Text("No complaints yet")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(.uiTextPrimary)
            
            Text("Submit your first complaint to get started")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                showingSubmitComplaint = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Submit Complaint")
                }
                .font(AppTheme.Fonts.button)
                .foregroundColor(.white)
                .padding(.horizontal, AppTheme.paddingLarge)
                .padding(.vertical, AppTheme.paddingSmall)
                .background(AppTheme.Gradients.primaryGradient)
                .cornerRadius(AppTheme.cornerRadius)
            }
            .padding(.top, AppTheme.Spacing.sm)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.paddingLarge)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
}

// MARK: - Dashboard Stat Card
struct DashboardStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Fonts.title)
                .foregroundColor(.uiTextPrimary)
            
            Text(title)
                .font(AppTheme.Fonts.caption2)
                .foregroundColor(.uiTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 6, x: 0, y: 2)
    }
}

struct ResidentDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ResidentDashboardView()
        }
    }
}

