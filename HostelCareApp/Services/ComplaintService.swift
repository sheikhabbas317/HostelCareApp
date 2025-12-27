import Foundation
import Combine

class ComplaintService: ObservableObject {
    static let shared = ComplaintService()
    
    @Published var complaints: [Complaint] = []
    
    private init() {
        // Load mock data
        loadMockComplaints()
    }
    
    // MARK: - Mock Data
    private func loadMockComplaints() {
        // Use a common userID that matches the login service
        let defaultUserID = "user123"
        
        let mockComplaints = [
            Complaint(
                category: .maintenance,
                title: "Broken Window in Room 101",
                description: "The window in room 101 has a large crack and needs immediate replacement. It's causing air leaks.",
                timestamp: Date().addingTimeInterval(-86400 * 2),
                userID: defaultUserID,
                isAnonymous: false,
                status: .inProgress
            ),
            Complaint(
                category: .cleanliness,
                title: "Common Area Needs Cleaning",
                description: "The common area on the ground floor is very dirty and needs thorough cleaning.",
                timestamp: Date().addingTimeInterval(-86400 * 5),
                userID: defaultUserID,
                isAnonymous: true,
                status: .underReview
            ),
            Complaint(
                category: .waterSupply,
                title: "Low Water Pressure",
                description: "Water pressure in Block B has been very low for the past week. Please investigate.",
                timestamp: Date().addingTimeInterval(-86400 * 7),
                userID: defaultUserID,
                isAnonymous: false,
                status: .resolved
            ),
            Complaint(
                category: .electrical,
                title: "Flickering Lights in Corridor",
                description: "The lights in the third floor corridor keep flickering. This is a safety concern.",
                timestamp: Date().addingTimeInterval(-3600 * 12),
                userID: defaultUserID,
                isAnonymous: false,
                status: .submitted
            ),
            Complaint(
                category: .security,
                title: "Security Gate Not Working",
                description: "The main security gate is not closing properly. This is a serious security issue.",
                timestamp: Date().addingTimeInterval(-3600 * 6),
                userID: defaultUserID,
                isAnonymous: false,
                status: .assigned
            )
        ]
        
        self.complaints = mockComplaints
    }
    
    // MARK: - CRUD Operations
    func fetchComplaints(for userID: String?, role: UserRole) async throws -> [Complaint] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        if role == .admin || role == .staff {
            return complaints
        } else if let userID = userID {
            // For residents, return all complaints that match their userID
            // This handles both "user123" (mock data) and any logged-in user
            return complaints.filter { $0.userID == userID }
        }
        return []
    }
    
    func createComplaint(_ complaint: Complaint) async throws {
        try await Task.sleep(nanoseconds: 500_000_000)
        
        let newComplaintID = UUID().uuidString
        let newTimestamp = Date()
        
        await MainActor.run {
            var newComplaint = complaint
            newComplaint.id = newComplaintID
            newComplaint.timestamp = newTimestamp
            newComplaint.status = .submitted
            complaints.insert(newComplaint, at: 0)
        }
    }
    
    func updateComplaintStatus(_ complaintID: String, status: ComplaintStatus) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        
        await MainActor.run {
            if let index = complaints.firstIndex(where: { $0.id == complaintID }) {
                complaints[index].status = status
            }
        }
    }
    
    func getComplaint(by id: String) -> Complaint? {
        return complaints.first { $0.id == id }
    }
    
    func getComplaintsByStatus(_ status: ComplaintStatus, for userID: String?, role: UserRole) -> [Complaint] {
        let filtered = role == .admin ? complaints : complaints.filter { $0.userID == userID }
        return filtered.filter { $0.status == status }
    }
    
    func getComplaintsByCategory(_ category: ComplaintCategory, for userID: String?, role: UserRole) -> [Complaint] {
        let filtered = role == .admin ? complaints : complaints.filter { $0.userID == userID }
        return filtered.filter { $0.category == category }
    }
}

