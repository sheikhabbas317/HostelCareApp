import Foundation

struct AdminNote: Identifiable, Codable {
    var id: String
    let complaintID: String
    var assignedStaffMember: String
    var comments: String
    var updateTimestamp: Date
    
    init(id: String = UUID().uuidString,
         complaintID: String,
         assignedStaffMember: String,
         comments: String,
         updateTimestamp: Date = Date()) {
        self.id = id
        self.complaintID = complaintID
        self.assignedStaffMember = assignedStaffMember
        self.comments = comments
        self.updateTimestamp = updateTimestamp
    }
}
