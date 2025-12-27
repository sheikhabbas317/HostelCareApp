import Foundation

struct UserStorage {
    private static let usersKey = "saved_users"
    private static let encoder = JSONEncoder()
    private static let decoder = JSONDecoder()
    
    // MARK: - User Data Structure
    struct StoredUserData: Codable {
        let id: String
        let email: String
        let password: String // In production, this should be hashed
        let fullName: String
        let role: UserRole
        let hostelLocation: String?
        let blockNumber: String?
        let managerID: String?
        let adminID: String?
    }
    
    // MARK: - Save User
    static func saveUser(email: String, password: String, fullName: String, role: UserRole, hostelLocation: String?, blockNumber: String?, managerID: String?, adminID: String?) -> String {
        let userID: String
        switch role {
        case .admin:
            userID = "admin\(UUID().uuidString.prefix(8))"
        case .staff:
            userID = "staff\(UUID().uuidString.prefix(8))"
        case .resident:
            userID = UUID().uuidString
        }
        
        let userData = StoredUserData(
            id: userID,
            email: email.lowercased(),
            password: password, // In production, hash this password
            fullName: fullName,
            role: role,
            hostelLocation: hostelLocation,
            blockNumber: blockNumber,
            managerID: managerID,
            adminID: adminID
        )
        
        var users = getAllUsers()
        users.append(userData)
        
        if let encoded = try? encoder.encode(users) {
            UserDefaults.standard.set(encoded, forKey: usersKey)
        }
        
        return userID
    }
    
    // MARK: - Get All Users
    static func getAllUsers() -> [StoredUserData] {
        guard let data = UserDefaults.standard.data(forKey: usersKey),
              let users = try? decoder.decode([StoredUserData].self, from: data) else {
            return []
        }
        return users
    }
    
    // MARK: - Find User by Email
    static func findUser(email: String, password: String) -> StoredUserData? {
        let users = getAllUsers()
        return users.first { $0.email.lowercased() == email.lowercased() && $0.password == password }
    }
    
    // MARK: - Find User by ID
    static func findUser(id: String) -> StoredUserData? {
        let users = getAllUsers()
        return users.first { $0.id == id }
    }
    
    // MARK: - Check if Email Exists
    static func emailExists(_ email: String) -> Bool {
        let users = getAllUsers()
        return users.contains { $0.email.lowercased() == email.lowercased() }
    }
}

