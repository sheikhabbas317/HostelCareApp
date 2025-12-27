import Foundation
import SwiftUI

class SubmitComplaintViewModel: ObservableObject {
    @Published var title = ""
    @Published var description = ""
    @Published var selectedCategory: ComplaintCategory = .other
    @Published var selectedImage: UIImage? = nil
    @Published var isAnonymous = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSubmitted = false
    
    private let complaintService = ComplaintService.shared
    private let authService = AuthService.shared
    
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !description.trimmingCharacters(in: .whitespaces).isEmpty &&
        description.count >= 10
    }
    
    func submitComplaint() {
        guard isValid, let userID = authService.currentUser?.id else {
            errorMessage = "Please fill in all required fields"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let complaint = Complaint(
                    category: selectedCategory,
                    title: title.trimmingCharacters(in: .whitespaces),
                    description: description.trimmingCharacters(in: .whitespaces),
                    imageURL: nil, // In real app, upload image first
                    timestamp: Date(),
                    userID: userID,
                    isAnonymous: isAnonymous,
                    status: .submitted
                )
                
                try await complaintService.createComplaint(complaint)
                
                await MainActor.run {
                    self.isSubmitted = true
                    self.isLoading = false
                    self.resetForm()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func resetForm() {
        title = ""
        description = ""
        selectedCategory = .other
        selectedImage = nil
        isAnonymous = false
        errorMessage = nil
    }
}

