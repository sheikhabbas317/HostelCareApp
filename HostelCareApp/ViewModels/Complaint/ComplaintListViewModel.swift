import Foundation
import Combine

class ComplaintListViewModel: ObservableObject {
    @Published var complaints: [Complaint] = []
    @Published var filteredComplaints: [Complaint] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedStatus: ComplaintStatus? = nil
    @Published var selectedCategory: ComplaintCategory? = nil
    
    private let complaintService = ComplaintService.shared
    private let authService = AuthService.shared
    private var cancellables = Set<AnyCancellable>()
    
    var userRole: UserRole {
        authService.currentUser?.role ?? .resident
    }
    
    var currentUserID: String? {
        authService.currentUser?.id
    }
    
    init() {
        setupBindings()
    }
    
    private func setupBindings() {
        // Combine search text, status, and category filters
        Publishers.CombineLatest3(
            $searchText,
            $selectedStatus,
            $selectedCategory
        )
        .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
        .map { [weak self] searchText, status, category -> [Complaint] in
            guard let self = self else { return [] }
            var filtered = self.complaints
            
            // Filter by search text
            if !searchText.isEmpty {
                filtered = filtered.filter { complaint in
                    complaint.title.localizedCaseInsensitiveContains(searchText) ||
                    complaint.description.localizedCaseInsensitiveContains(searchText) ||
                    complaint.category.rawValue.localizedCaseInsensitiveContains(searchText)
                }
            }
            
            // Filter by status
            if let status = status {
                filtered = filtered.filter { $0.status == status }
            }
            
            // Filter by category
            if let category = category {
                filtered = filtered.filter { $0.category == category }
            }
            
            return filtered
        }
        .assign(to: &$filteredComplaints)
    }
    
    func loadComplaints() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedComplaints = try await complaintService.fetchComplaints(
                    for: currentUserID,
                    role: userRole
                )
                
                await MainActor.run {
                    self.complaints = fetchedComplaints
                    // Initialize filtered complaints with all complaints when loaded
                    self.filteredComplaints = fetchedComplaints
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
    
    func clearFilters() {
        searchText = ""
        selectedStatus = nil
        selectedCategory = nil
    }
    
    var hasActiveFilters: Bool {
        !searchText.isEmpty || selectedStatus != nil || selectedCategory != nil
    }
    
    var stats: (total: Int, submitted: Int, inProgress: Int, resolved: Int) {
        let total = complaints.count
        let submitted = complaints.filter { $0.status == .submitted }.count
        let inProgress = complaints.filter { $0.status == .inProgress || $0.status == .assigned || $0.status == .underReview }.count
        let resolved = complaints.filter { $0.status == .resolved }.count
        
        return (total, submitted, inProgress, resolved)
    }
}

