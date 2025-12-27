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
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Mock Validation - password is "password" for all users
        guard password == "password" else {
            throw NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])
        }
        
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
    }
    
    func signUp(email: String, password: String, fullName: String, role: UserRole, hostelLocation: String?, blockNumber: String?) async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let userID: String
        switch role {
        case .admin:
            userID = "admin\(UUID().uuidString.prefix(8))"
        case .staff:
            userID = "staff\(UUID().uuidString.prefix(8))"
        case .resident:
            userID = UUID().uuidString
        }
        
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
        
        // In real app: Create Auth user -> Create Firestore document
    }
    
    func signOut() {
        self.currentUser = nil
        self.isAuthenticated = false
    }
}
