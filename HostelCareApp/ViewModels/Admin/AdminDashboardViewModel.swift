import Foundation

class AdminDashboardViewModel: ObservableObject {
    @Published var totalComplaints = 0
    @Published var pendingComplaints = 0
    @Published var inProgressComplaints = 0
    @Published var resolvedComplaints = 0
    @Published var recentComplaints: [Complaint] = []
    @Published var isLoading = false
    
    private let complaintService = ComplaintService.shared
    
    func loadDashboardData() {
        isLoading = true
        
        Task {
            do {
                let allComplaints = try await complaintService.fetchComplaints(for: nil, role: .admin)
                
                await MainActor.run {
                    self.totalComplaints = allComplaints.count
                    self.pendingComplaints = allComplaints.filter { $0.status == .submitted || $0.status == .underReview }.count
                    self.inProgressComplaints = allComplaints.filter { $0.status == .inProgress || $0.status == .assigned }.count
                    self.resolvedComplaints = allComplaints.filter { $0.status == .resolved }.count
                    self.recentComplaints = Array(allComplaints.prefix(5))
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
    
    var resolutionRate: Double {
        guard totalComplaints > 0 else { return 0 }
        return Double(resolvedComplaints) / Double(totalComplaints) * 100
    }
}

