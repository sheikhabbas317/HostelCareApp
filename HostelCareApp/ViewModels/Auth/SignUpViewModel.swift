import Foundation

class SignUpViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var fullName = ""
    @Published var hostelLocation = ""
    @Published var blockNumber = ""
    @Published var selectedRole: UserRole = .resident
    @Published var managerID = ""
    @Published var adminID = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let authService = AuthService.shared
    
    // Valid manager/admin IDs for demo (in real app, these would be validated against a database)
    private let validManagerIDs = ["123456", "654321", "111111"]
    private let validAdminIDs = ["000000", "999999", "888888"]
    
    var isValid: Bool {
        let baseValid = !email.isEmpty && !password.isEmpty && !fullName.isEmpty
        
        switch selectedRole {
        case .resident:
            return baseValid
        case .staff:
            return baseValid && managerID.count == 6 && validManagerIDs.contains(managerID)
        case .admin:
            return baseValid && adminID.count == 6 && validAdminIDs.contains(adminID)
        }
    }
    
    var roleIDErrorMessage: String? {
        switch selectedRole {
        case .staff:
            if !managerID.isEmpty && managerID.count != 6 {
                return "Manager ID must be 6 digits"
            } else if !managerID.isEmpty && !validManagerIDs.contains(managerID) {
                return "Invalid Manager ID. Valid IDs: 123456, 654321, 111111"
            }
            return nil
        case .admin:
            if !adminID.isEmpty && adminID.count != 6 {
                return "Admin ID must be 6 digits"
            } else if !adminID.isEmpty && !validAdminIDs.contains(adminID) {
                return "Invalid Admin ID. Valid IDs: 000000, 999999, 888888"
            }
            return nil
        case .resident:
            return nil
        }
    }
    
    func signUp() {
        guard isValid else {
            if let roleError = roleIDErrorMessage {
                errorMessage = roleError
            } else {
                errorMessage = "Please fill in all required fields"
            }
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                try await authService.signUp(
                    email: email,
                    password: password,
                    fullName: fullName,
                    role: selectedRole,
                    hostelLocation: hostelLocation.isEmpty ? nil : hostelLocation,
                    blockNumber: blockNumber.isEmpty ? nil : blockNumber,
                    managerID: selectedRole == .staff ? managerID : nil,
                    adminID: selectedRole == .admin ? adminID : nil
                )
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}
