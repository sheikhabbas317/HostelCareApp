import SwiftUI

struct SignUpView: View {
    @StateObject private var viewModel = SignUpViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.uiBackground.edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: AppTheme.padding) {
                    // Header
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Create Account")
                            .font(AppTheme.Fonts.largeTitle)
                            .foregroundColor(.brandPrimary)
                        
                        Text("Join the hostel community to report and track issues.")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(.uiTextSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 40)
                    .padding(.horizontal, AppTheme.padding)
                    
                    // Form
                    VStack(spacing: 20) {
                        // Role Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Account Type")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(.uiTextSecondary)
                            
                            HStack(spacing: AppTheme.Spacing.sm) {
                                SignUpRoleButton(
                                    role: .resident,
                                    icon: "person.fill",
                                    title: "Resident",
                                    isSelected: viewModel.selectedRole == .resident
                                ) {
                                    withAnimation {
                                        viewModel.selectedRole = .resident
                                        viewModel.managerID = ""
                                        viewModel.adminID = ""
                                    }
                                }
                                
                                SignUpRoleButton(
                                    role: .staff,
                                    icon: "person.badge.shield.checkmark.fill",
                                    title: "Manager",
                                    isSelected: viewModel.selectedRole == .staff
                                ) {
                                    withAnimation {
                                        viewModel.selectedRole = .staff
                                        viewModel.adminID = ""
                                    }
                                }
                                
                                SignUpRoleButton(
                                    role: .admin,
                                    icon: "person.crop.circle.badge.checkmark",
                                    title: "Admin",
                                    isSelected: viewModel.selectedRole == .admin
                                ) {
                                    withAnimation {
                                        viewModel.selectedRole = .admin
                                        viewModel.managerID = ""
                                    }
                                }
                            }
                        }
                        
                        CustomTextField(
                            title: "Full Name",
                            text: $viewModel.fullName,
                            icon: "person",
                            placeholder: "Enter your full name"
                        )
                        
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
                            placeholder: "Create a password"
                        )
                        
                        // Manager ID Field
                        if viewModel.selectedRole == .staff {
                            CustomTextField(
                                title: "Manager ID (6 digits)",
                                text: $viewModel.managerID,
                                icon: "key.fill",
                                keyboardType: .numberPad,
                                placeholder: "Enter 6-digit Manager ID"
                            )
                            .onChange(of: viewModel.managerID) { oldValue, newValue in
                                // Limit to 6 digits and numbers only
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered.count <= 6 {
                                    viewModel.managerID = filtered
                                } else {
                                    viewModel.managerID = String(filtered.prefix(6))
                                }
                            }
                            
                            if let roleError = viewModel.roleIDErrorMessage {
                                HStack(spacing: 8) {
                                    Image(systemName: "info.circle.fill")
                                        .font(.system(size: 14))
                                    Text(roleError)
                                        .font(AppTheme.Fonts.caption2)
                                }
                                .foregroundColor(.statusWarning)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, AppTheme.paddingSmall)
                            } else {
                                Text("Valid Manager IDs: 123456, 654321, 111111")
                                    .font(AppTheme.Fonts.caption2)
                                    .foregroundColor(.uiTextSecondary.opacity(0.7))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, AppTheme.paddingSmall)
                            }
                        }
                        
                        // Admin ID Field
                        if viewModel.selectedRole == .admin {
                            CustomTextField(
                                title: "Admin ID (6 digits)",
                                text: $viewModel.adminID,
                                icon: "key.fill",
                                keyboardType: .numberPad,
                                placeholder: "Enter 6-digit Admin ID"
                            )
                            .onChange(of: viewModel.adminID) { oldValue, newValue in
                                // Limit to 6 digits and numbers only
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered.count <= 6 {
                                    viewModel.adminID = filtered
                                } else {
                                    viewModel.adminID = String(filtered.prefix(6))
                                }
                            }
                            
                            if let roleError = viewModel.roleIDErrorMessage {
                                HStack(spacing: 8) {
                                    Image(systemName: "info.circle.fill")
                                        .font(.system(size: 14))
                                    Text(roleError)
                                        .font(AppTheme.Fonts.caption2)
                                }
                                .foregroundColor(.statusWarning)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, AppTheme.paddingSmall)
                            } else {
                                Text("Valid Admin IDs: 000000, 999999, 888888")
                                    .font(AppTheme.Fonts.caption2)
                                    .foregroundColor(.uiTextSecondary.opacity(0.7))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, AppTheme.paddingSmall)
                            }
                        }
                        
                        // Optional Fields (only for residents)
                        if viewModel.selectedRole == .resident {
                            HStack(spacing: 15) {
                                CustomTextField(
                                    title: "Hostel (Optional)",
                                    text: $viewModel.hostelLocation,
                                    icon: "building",
                                    placeholder: "e.g., Boys Hostel A"
                                )
                                
                                CustomTextField(
                                    title: "Block (Optional)",
                                    text: $viewModel.blockNumber,
                                    icon: "number",
                                    keyboardType: .numberPad,
                                    placeholder: "Block #"
                                )
                            }
                        }
                        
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
                            title: "Create Account",
                            icon: "person.badge.plus",
                            isLoading: viewModel.isLoading
                        ) {
                            viewModel.signUp()
                        }
                        .disabled(!viewModel.isValid || viewModel.isLoading)
                        .opacity(viewModel.isValid ? 1.0 : 0.6)
                    }
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.top, 20)
                    
                    Spacer()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Sign Up Role Button
struct SignUpRoleButton: View {
    let role: UserRole
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 18))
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

struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SignUpView()
        }
    }
}
