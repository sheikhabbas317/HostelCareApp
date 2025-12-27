import Foundation
import Combine

class ManagerService: ObservableObject {
    static let shared = ManagerService()
    
    @Published var managers: [Manager] = []
    
    private let complaintService = ComplaintService.shared
    
    private init() {
        loadMockManagers()
    }
    
    // MARK: - Mock Managers
    private func loadMockManagers() {
        let mockManagers = [
            Manager(
                id: "manager1",
                userID: "staff1",
                fullName: "Ahmad Ali",
                email: "ahmad.ali@hostel.com",
                contact: "+92 302 1156683",
                managerID: "123456",
                dateOfJoining: Calendar.current.date(from: DateComponents(year: 2021, month: 3, day: 18)) ?? Date(),
                complaintsSolved: 278,
                complaintsSupervising: 23
            ),
            Manager(
                id: "manager2",
                userID: "staff2",
                fullName: "Fatima Khan",
                email: "fatima.khan@hostel.com",
                contact: "+92 321 9876543",
                managerID: "654321",
                dateOfJoining: Calendar.current.date(from: DateComponents(year: 2020, month: 6, day: 15)) ?? Date(),
                complaintsSolved: 342,
                complaintsSupervising: 18
            ),
            Manager(
                id: "manager3",
                userID: "staff3",
                fullName: "Hassan Raza",
                email: "hassan.raza@hostel.com",
                contact: "+92 333 4567890",
                managerID: "111111",
                dateOfJoining: Calendar.current.date(from: DateComponents(year: 2022, month: 1, day: 10)) ?? Date(),
                complaintsSolved: 156,
                complaintsSupervising: 12
            )
        ]
        
        self.managers = mockManagers
    }
    
    // MARK: - Manager Operations
    func addManager(userID: String, fullName: String, email: String, managerID: String, contact: String? = nil) {
        // Check if manager already exists
        if managers.contains(where: { $0.managerID == managerID || $0.userID == userID }) {
            return
        }
        
        let newManager = Manager(
            userID: userID,
            fullName: fullName,
            email: email,
            contact: contact ?? "+92 XXX XXXXXXX", // Default contact if not provided
            managerID: managerID,
            dateOfJoining: Date(),
            complaintsSolved: 0,
            complaintsSupervising: 0
        )
        
        // Update on main thread for immediate UI update
        DispatchQueue.main.async {
            self.managers.append(newManager)
            // Update stats in background
            self.updateManagerStats()
        }
        
        // Post notification for any views that need it
        NotificationCenter.default.post(name: NSNotification.Name("ManagerListUpdated"), object: nil)
    }
    
    func getAllManagers() -> [Manager] {
        return managers
    }
    
    func getManager(by id: String) -> Manager? {
        return managers.first { $0.id == id || $0.userID == id }
    }
    
    func getManagerByManagerID(_ managerID: String) -> Manager? {
        return managers.first { $0.managerID == managerID }
    }
    
    func removeManager(managerID: String) {
        DispatchQueue.main.async {
            self.managers.removeAll { $0.id == managerID || $0.userID == managerID || $0.managerID == managerID }
        }
        NotificationCenter.default.post(name: NSNotification.Name("ManagerListUpdated"), object: nil)
    }
    
    // MARK: - Statistics
    func updateManagerStats() {
        Task {
            // Get all complaints
            let allComplaints = try? await complaintService.fetchComplaints(for: nil, role: .admin)
            
            await MainActor.run {
                // Update stats for each manager
                for index in 0..<self.managers.count {
                    // Count resolved complaints (solved)
                    let solved = (allComplaints ?? []).filter { complaint in
                        complaint.status == .resolved
                    }.count
                    
                    // Count complaints in progress (supervising)
                    let supervising = (allComplaints ?? []).filter { complaint in
                        complaint.status == .inProgress || complaint.status == .assigned || complaint.status == .underReview
                    }.count
                    
                    // For demo purposes, distribute stats (in real app, this would be based on assignment)
                    // Simple distribution based on manager index
                    let managerSolved = solved / max(managers.count, 1) + (index == 0 ? solved % max(managers.count, 1) : 0)
                    let managerSupervising = supervising / max(managers.count, 1) + (index == 0 ? supervising % max(managers.count, 1) : 0)
                    
                    self.managers[index].complaintsSolved = managerSolved
                    self.managers[index].complaintsSupervising = managerSupervising
                }
            }
        }
    }
    
    func refreshManagerStats() {
        updateManagerStats()
    }
}

