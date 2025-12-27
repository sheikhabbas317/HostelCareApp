import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @State private var showingSignUp = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.uiBackground.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: AppTheme.padding) {
                    Spacer()
                    
                    // Logo/Header
                    VStack(spacing: 10) {
                        Image(systemName: "building.2.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.brandPrimary)
                        
                        Text("HostelCare")
                            .font(AppTheme.Fonts.largeTitle)
                            .foregroundColor(.brandPrimary)
                        
                        Text("Secure Accommodation Management")
                            .font(AppTheme.Fonts.caption)
                            .foregroundColor(.uiTextSecondary)
                    }
                    .padding(.bottom, 40)
                    
                    // Form
                    VStack(spacing: 20) {
                        // Role Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Login As")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(.uiTextSecondary)
                            
                            HStack(spacing: AppTheme.Spacing.sm) {
                                RoleButton(
                                    role: .resident,
                                    icon: "person.fill",
                                    title: "Resident",
                                    isSelected: viewModel.selectedRole == .resident
                                ) {
                                    viewModel.selectedRole = .resident
                                }
                                
                                RoleButton(
                                    role: .staff,
                                    icon: "person.badge.shield.checkmark.fill",
                                    title: "Manager",
                                    isSelected: viewModel.selectedRole == .staff
                                ) {
                                    viewModel.selectedRole = .staff
                                }
                                
                                RoleButton(
                                    role: .admin,
                                    icon: "person.crop.circle.badge.checkmark",
                                    title: "Admin",
                                    isSelected: viewModel.selectedRole == .admin
                                ) {
                                    viewModel.selectedRole = .admin
                                }
                            }
                        }
                        
                        CustomTextField(
                            title: "Email",
                            text: $viewModel.email,
                            icon: "envelope",
                            keyboardType: .emailAddress,
                            placeholder: "Enter your email"
                        )
                        
                        CustomTextField(
                            title: "Password",
                            text: $viewModel.password,
                            icon: "lock",
                            isSecure: true,
                            placeholder: "Enter your password"
                        )
                        
                        Text("Use password: 'password' for demo")
                            .font(AppTheme.Fonts.caption2)
                            .foregroundColor(.uiTextSecondary.opacity(0.7))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        if let error = viewModel.errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 14))
                                Text(error)
                                    .font(AppTheme.Fonts.caption)
                            }
                            .foregroundColor(.statusError)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.statusError.opacity(0.1))
                            .cornerRadius(AppTheme.cornerRadiusSmall)
                        }
                        
                        PrimaryButton(
                            title: "Sign In",
                            icon: "arrow.right",
                            isLoading: viewModel.isLoading
                        ) {
                            viewModel.login()
                        }
                        .disabled(!viewModel.isValid || viewModel.isLoading)
                        .opacity(viewModel.isValid ? 1.0 : 0.6)
                    }
                    .padding(.horizontal, AppTheme.padding)
                    
                    Spacer()
                    
                    // Footer
                    HStack {
                        Text("Don't have an account?")
                            .foregroundColor(.uiTextSecondary)
                            .font(AppTheme.Fonts.body)
                        
                        NavigationLink(destination: SignUpView()) {
                            Text("Sign Up")
                                .font(AppTheme.Fonts.headline)
                                .foregroundColor(.brandPrimary)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Role Button
struct RoleButton: View {
    let role: UserRole
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(AppTheme.Fonts.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.brandPrimary : Color.uiSurface)
            .foregroundColor(isSelected ? .white : .uiTextSecondary)
            .cornerRadius(AppTheme.cornerRadiusSmall)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                    .stroke(isSelected ? Color.brandPrimary : Color.uiBorder, lineWidth: isSelected ? 2 : 1)
            )
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
