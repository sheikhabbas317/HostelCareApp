import Foundation

struct Complaint: Identifiable, Codable {
    var id: String
    var category: ComplaintCategory
    var title: String // Short summary
    var description: String
    var imageURL: String?
    var timestamp: Date
    var userID: String // The actual user ID
    var isAnonymous: Bool // If true, hide details in admin view
    var status: ComplaintStatus
    var adminNoteID: String? // Link to admin notes if any
    
    init(id: String = UUID().uuidString,
         category: ComplaintCategory,
         title: String,
         description: String,
         imageURL: String? = nil,
         timestamp: Date = Date(),
         userID: String,
         isAnonymous: Bool = false,
         status: ComplaintStatus = .submitted) {
        self.id = id
        self.category = category
        self.title = title
        self.description = description
        self.imageURL = imageURL
        self.timestamp = timestamp
        self.userID = userID
        self.isAnonymous = isAnonymous
        self.status = status
    }
}
