import Foundation

class ComplaintDetailViewModel: ObservableObject {
    @Published var complaint: Complaint?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let complaintService = ComplaintService.shared
    private let authService = AuthService.shared
    
    var currentUserID: String? {
        authService.currentUser?.id
    }
    
    var userRole: UserRole {
        authService.currentUser?.role ?? .resident
    }
    
    var canUpdateStatus: Bool {
        userRole == .admin || userRole == .staff
    }
    
    func loadComplaint(id: String) {
        isLoading = true
        errorMessage = nil
        
        // Simulate loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.complaint = self.complaintService.getComplaint(by: id)
            self.isLoading = false
            
            if self.complaint == nil {
                self.errorMessage = "Complaint not found"
            }
        }
    }
    
    func updateStatus(_ status: ComplaintStatus) {
        guard let complaintID = complaint?.id else { return }
        
        isLoading = true
        
        Task {
            do {
                try await complaintService.updateComplaintStatus(complaintID, status: status)
                
                await MainActor.run {
                    self.complaint?.status = status
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}

