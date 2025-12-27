import Foundation

struct Manager: Identifiable, Codable {
    let id: String
    let userID: String // Link to User model
    let fullName: String
    let email: String
    let contact: String // Phone number
    let managerID: String // 6-digit manager ID
    let dateOfJoining: Date
    var complaintsSolved: Int = 0
    var complaintsSupervising: Int = 0
    
    init(id: String = UUID().uuidString,
         userID: String,
         fullName: String,
         email: String,
         contact: String,
         managerID: String,
         dateOfJoining: Date,
         complaintsSolved: Int = 0,
         complaintsSupervising: Int = 0) {
        self.id = id
        self.userID = userID
        self.fullName = fullName
        self.email = email
        self.contact = contact
        self.managerID = managerID
        self.dateOfJoining = dateOfJoining
        self.complaintsSolved = complaintsSolved
        self.complaintsSupervising = complaintsSupervising
    }
    
    var initials: String {
        let formatter = PersonNameComponentsFormatter()
        if let components = formatter.personNameComponents(from: fullName) {
            formatter.style = .abbreviated
            return formatter.string(from: components)
        }
        return String(fullName.prefix(2)).uppercased()
    }
}

