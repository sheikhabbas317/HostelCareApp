import SwiftUI

struct ManagerDetailView: View {
    let managerID: String
    var isAdmin: Bool = false
    @StateObject private var managerService = ManagerService.shared
    @State private var manager: Manager?
    @State private var showingDeleteAlert = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            if let manager = manager {
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Profile Header
                        profileHeader(manager: manager)
                            .padding(.horizontal, AppTheme.padding)
                            .padding(.top, AppTheme.Spacing.md)
                        
                        // Stats Cards
                        statsSection(manager: manager)
                            .padding(.horizontal, AppTheme.padding)
                        
                        // Details Card
                        detailsCard(manager: manager)
                            .padding(.horizontal, AppTheme.padding)
                        
                        // Remove Manager Button (Admin Only)
                        if isAdmin {
                            removeManagerButton
                                .padding(.horizontal, AppTheme.padding)
                        }
                    }
                    .padding(.bottom, AppTheme.paddingLarge)
                }
            } else {
                VStack(spacing: AppTheme.Spacing.lg) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.brandPrimary)
                    Text("Loading manager details...")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.uiTextSecondary)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showingDeleteAlert) {
            Alert(
                title: Text("Remove Manager"),
                message: Text("Are you sure you want to remove \(manager?.fullName ?? "this manager")? This action cannot be undone."),
                primaryButton: .destructive(Text("Remove")) {
                    removeManager()
                },
                secondaryButton: .cancel()
            )
        }
        .onAppear {
            loadManager()
        }
    }
    
    private func loadManager() {
        manager = managerService.getManager(by: managerID)
    }
    
    // MARK: - Profile Header
    private func profileHeader(manager: Manager) -> some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(AppTheme.Gradients.primaryGradient)
                    .frame(width: 100, height: 100)
                    .shadow(color: Color.brandPrimary.opacity(0.3), radius: 12, x: 0, y: 4)
                
                Text(manager.initials)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text(manager.fullName)
                .font(AppTheme.Fonts.title)
                .foregroundColor(.uiTextPrimary)
            
            Text("Manager ID: \(manager.managerID)")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.brandPrimary)
                .padding(.horizontal, AppTheme.padding)
                .padding(.vertical, AppTheme.paddingSmall)
                .background(Color.brandPrimary.opacity(0.1))
                .cornerRadius(AppTheme.cornerRadiusSmall)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.lg)
    }
    
    // MARK: - Stats Section
    private func statsSection(manager: Manager) -> some View {
        HStack(spacing: AppTheme.Spacing.md) {
            StatBox(
                title: "Complaints Solved",
                value: "\(manager.complaintsSolved)",
                icon: "checkmark.circle.fill",
                color: .statusSuccess
            )
            
            StatBox(
                title: "Currently Supervising",
                value: "\(manager.complaintsSupervising)",
                icon: "eye.fill",
                color: .statusInfo
            )
        }
    }
    
    // MARK: - Details Card
    private func detailsCard(manager: Manager) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Manager Details")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(Color.uiBorder.opacity(0.5))
            
            DetailRow(
                icon: "person.fill",
                title: "Name",
                value: manager.fullName
            )
            
            DetailRow(
                icon: "phone.fill",
                title: "Contact",
                value: manager.contact
            )
            
            DetailRow(
                icon: "calendar.fill",
                title: "Date of Joining",
                value: manager.dateOfJoining.formattedDateLong()
            )
            
            DetailRow(
                icon: "envelope.fill",
                title: "Email",
                value: manager.email
            )
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Remove Manager Button
    private var removeManagerButton: some View {
        Button(action: {
            showingDeleteAlert = true
        }) {
            HStack {
                Image(systemName: "trash.fill")
                Text("Remove Manager")
                    .font(AppTheme.Fonts.button)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(LinearGradient(
                colors: [.statusError, .statusError.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            ))
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: Color.statusError.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
    
    private func removeManager() {
        guard let manager = manager else { return }
        // Remove manager (this will automatically update via @Published)
        managerService.removeManager(managerID: manager.id)
        // Dismiss immediately - the list will update automatically
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Supporting Views
struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(.uiTextPrimary)
            
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.uiTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 6, x: 0, y: 2)
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.brandPrimary)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(.uiTextSecondary)
                
                Text(value)
                    .font(AppTheme.Fonts.bodyBold)
                    .foregroundColor(.uiTextPrimary)
            }
            
            Spacer()
        }
        .padding(.vertical, AppTheme.Spacing.sm)
    }
}

struct ManagerDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ManagerDetailView(managerID: "manager1")
        }
    }
}

