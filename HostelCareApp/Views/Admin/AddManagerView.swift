import SwiftUI

struct AddManagerView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var managerService = ManagerService.shared
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var contact = ""
    @State private var managerID = ""
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var isValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        email.contains("@") &&
        managerID.count == 6 &&
        managerID.allSatisfy { $0.isNumber }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Gradients.backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Add New Manager")
                                .font(AppTheme.Fonts.largeTitle)
                                .foregroundColor(.uiTextPrimary)
                            
                            Text("Register a new manager to the system")
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(.uiTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.md)
                        
                        VStack(spacing: AppTheme.Spacing.lg) {
                            CustomTextField(
                                title: "Full Name",
                                text: $fullName,
                                icon: "person",
                                placeholder: "Enter manager's full name"
                            )
                            
                            CustomTextField(
                                title: "Email",
                                text: $email,
                                icon: "envelope",
                                keyboardType: .emailAddress,
                                placeholder: "Enter email address"
                            )
                            
                            CustomTextField(
                                title: "Contact",
                                text: $contact,
                                icon: "phone",
                                keyboardType: .phonePad,
                                placeholder: "+92 XXX XXXXXXX"
                            )
                            
                            CustomTextField(
                                title: "Manager ID (6 digits)",
                                text: $managerID,
                                icon: "key.fill",
                                keyboardType: .numberPad,
                                placeholder: "Enter 6-digit Manager ID"
                            )
                            .onChange(of: managerID) { oldValue, newValue in
                                // Limit to 6 digits and numbers only
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered.count <= 6 {
                                    managerID = filtered
                                } else {
                                    managerID = String(filtered.prefix(6))
                                }
                            }
                            
                            if showingError {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 14))
                                    Text(errorMessage)
                                        .font(AppTheme.Fonts.caption)
                                }
                                .foregroundColor(.statusError)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color.statusError.opacity(0.1))
                                .cornerRadius(AppTheme.cornerRadiusSmall)
                            }
                            
                            PrimaryButton(
                                title: "Add Manager",
                                icon: "person.badge.plus",
                                isLoading: false
                            ) {
                                addManager()
                            }
                            .disabled(!isValid)
                            .opacity(isValid ? 1.0 : 0.6)
                        }
                        .padding(.horizontal, AppTheme.padding)
                    }
                    .padding(.bottom, AppTheme.paddingLarge)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.uiTextSecondary)
                }
            }
        }
    }
    
    private func addManager() {
        // Check if manager ID already exists
        if managerService.getManagerByManagerID(managerID) != nil {
            errorMessage = "Manager ID already exists. Please use a different ID."
            showingError = true
            return
        }
        
        // Generate a user ID for the new manager
        let userID = "staff\(UUID().uuidString.prefix(8))"
        
        // Add manager to the service (this will automatically update via @Published)
        managerService.addManager(
            userID: userID,
            fullName: fullName,
            email: email,
            managerID: managerID,
            contact: contact.isEmpty ? nil : contact
        )
        
        // Dismiss the view immediately - the list will update automatically via Combine
        presentationMode.wrappedValue.dismiss()
    }
}

struct AddManagerView_Previews: PreviewProvider {
    static var previews: some View {
        AddManagerView()
    }
}

