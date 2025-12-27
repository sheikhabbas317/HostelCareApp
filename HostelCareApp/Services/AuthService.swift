import Foundation
import Combine

// TODO: Unleash the full power of Firebase by importing these modules when you have added the Swift Package!
// import FirebaseAuth
// import FirebaseFirestore

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    
    private init() {
        // Check for existing session (Mocking for now)
        // In real app: if Auth.auth().currentUser != nil { fetchUserProfile... }
    }
    
    func login(email: String, password: String, role: UserRole) async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Try to find user in local storage
        if let storedUser = UserStorage.findUser(email: email, password: password) {
            // Verify role matches
            guard storedUser.role == role else {
                throw NSError(domain: "Auth", code: 403, userInfo: [NSLocalizedDescriptionKey: "Invalid role. Please select the correct role."])
            }
            
            let user = User(
                id: storedUser.id,
                email: storedUser.email,
                fullName: storedUser.fullName,
                role: storedUser.role,
                hostelLocation: storedUser.hostelLocation,
                blockNumber: storedUser.blockNumber,
                isAnonymous: false
            )
            
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
            }
            
            // Add manager to ManagerService if staff
            if storedUser.role == .staff, let managerID = storedUser.managerID {
                await MainActor.run {
                    ManagerService.shared.addManager(
                        userID: storedUser.id,
                        fullName: storedUser.fullName,
                        email: storedUser.email,
                        managerID: managerID
                    )
                }
            }
            
            return
        }
        
        // Fallback: Legacy mock users (for demo purposes)
        // This allows login with "password" for demo users
        if password == "password" {
            let user: User
            switch role {
            case .admin:
                user = User(id: "admin123", email: email, fullName: email.contains("@") ? email.components(separatedBy: "@").first?.capitalized ?? "Admin" : "Hostel Admin", role: .admin, hostelLocation: "Main Office", blockNumber: nil, isAnonymous: false)
            case .staff:
                user = User(id: "staff123", email: email, fullName: email.contains("@") ? email.components(separatedBy: "@").first?.capitalized ?? "Manager" : "Hostel Manager", role: .staff, hostelLocation: "Management Office", blockNumber: nil, isAnonymous: false)
            case .resident:
                user = User(id: "user123", email: email, fullName: email.contains("@") ? email.components(separatedBy: "@").first?.capitalized ?? "Resident" : "John Doe", role: .resident, hostelLocation: "Boys Hostel A", blockNumber: "101", isAnonymous: false)
            }
            
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
            }
            return
        }
        
        // If no user found, throw error
        throw NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid email or password"])
    }
    
    func signUp(email: String, password: String, fullName: String, role: UserRole, hostelLocation: String?, blockNumber: String?, managerID: String? = nil, adminID: String? = nil) async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Check if email already exists
        if UserStorage.emailExists(email) {
            throw NSError(domain: "Auth", code: 409, userInfo: [NSLocalizedDescriptionKey: "An account with this email already exists. Please login instead."])
        }
        
        // Save user to local storage
        let userID = UserStorage.saveUser(
            email: email,
            password: password,
            fullName: fullName,
            role: role,
            hostelLocation: hostelLocation,
            blockNumber: blockNumber,
            managerID: managerID,
            adminID: adminID
        )
        
        let newUser = User(
            id: userID,
            email: email,
            fullName: fullName,
            role: role,
            hostelLocation: hostelLocation,
            blockNumber: blockNumber,
            isAnonymous: false
        )
        
        await MainActor.run {
            self.currentUser = newUser
            self.isAuthenticated = true
        }
        
        // Add manager to ManagerService when staff signs up
        if role == .staff, let managerID = managerID {
            // Add manager immediately - this will trigger @Published update
            ManagerService.shared.addManager(
                userID: userID,
                fullName: fullName,
                email: email,
                managerID: managerID
            )
        }
        
        // In real app: Create Auth user -> Create Firestore document
    }
    
    func signOut() {
        self.currentUser = nil
        self.isAuthenticated = false
    }
}
