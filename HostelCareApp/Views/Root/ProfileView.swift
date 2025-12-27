import SwiftUI

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared
    @State private var showingSignOutAlert = false
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                    // Profile Header
                    profileHeader
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.lg)
                    
                    // Account Info Card
                    accountInfoCard
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Role Badge
                    roleBadge
                        .padding(.horizontal, AppTheme.padding)
                    
                    // Sign Out Button
                    signOutButton
                        .padding(.horizontal, AppTheme.padding)
                }
                .padding(.bottom, AppTheme.paddingLarge)
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.large)
        .alert(isPresented: $showingSignOutAlert) {
            Alert(
                title: Text("Sign Out"),
                message: Text("Are you sure you want to sign out?"),
                primaryButton: .destructive(Text("Sign Out")) {
                    authService.signOut()
                },
                secondaryButton: .cancel()
            )
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(AppTheme.Gradients.primaryGradient)
                    .frame(width: 100, height: 100)
                
                Text(authService.currentUser?.initials ?? "U")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .shadow(color: Color.brandPrimary.opacity(0.3), radius: 12, x: 0, y: 4)
            
            Text(authService.currentUser?.fullName ?? "User")
                .font(AppTheme.Fonts.title)
                .foregroundColor(.uiTextPrimary)
            
            Text(authService.currentUser?.email ?? "")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.lg)
    }
    
    // MARK: - Account Info Card
    private var accountInfoCard: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Text("Account Information")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(.uiTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
            
            InfoRow(
                icon: "person.fill",
                title: "Full Name",
                value: authService.currentUser?.fullName ?? "N/A"
            )
            
            if let location = authService.currentUser?.hostelLocation {
                InfoRow(
                    icon: "mappin.circle.fill",
                    title: "Hostel",
                    value: location
                )
            }
            
            if let block = authService.currentUser?.blockNumber {
                InfoRow(
                    icon: "building.2.fill",
                    title: "Block",
                    value: block
                )
            }
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Role Badge
    private var roleBadge: some View {
        HStack {
            Image(systemName: "person.badge.shield.checkmark.fill")
                .foregroundColor(.brandPrimary)
            
            Text("Role: \(authService.currentUser?.role.rawValue.capitalized ?? "Resident")")
                .font(AppTheme.Fonts.bodyBold)
                .foregroundColor(.uiTextPrimary)
            
            Spacer()
        }
        .padding(AppTheme.padding)
        .background(Color.brandPrimary.opacity(0.1))
        .cornerRadius(AppTheme.cornerRadius)
    }
    
    // MARK: - Sign Out Button
    private var signOutButton: some View {
        Button(action: {
            showingSignOutAlert = true
        }) {
            HStack {
                Image(systemName: "arrow.right.square.fill")
                Text("Sign Out")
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
}

// MARK: - Info Row
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.brandPrimary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(.uiTextSecondary)
                
                Text(value)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(.uiTextPrimary)
            }
            
            Spacer()
        }
        .padding(.vertical, AppTheme.Spacing.sm)
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ProfileView()
        }
    }
}

