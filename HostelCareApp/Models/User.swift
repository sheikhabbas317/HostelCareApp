import Foundation

struct User: Identifiable, Codable {
    let id: String
    let email: String
    let fullName: String
    let role: UserRole
    let hostelLocation: String?
    let blockNumber: String?
    var isAnonymous: Bool // Preference for default anonymity
    
    // For local convenience
    var initials: String {
        let formatter = PersonNameComponentsFormatter()
        if let components = formatter.personNameComponents(from: fullName) {
            formatter.style = .abbreviated
            return formatter.string(from: components)
        }
        return ""
    }
}

enum UserRole: String, Codable {
    case resident
    case admin
    case staff
}
