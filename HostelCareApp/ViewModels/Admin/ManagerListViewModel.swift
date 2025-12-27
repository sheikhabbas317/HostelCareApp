import Foundation
import Combine

class ManagerListViewModel: ObservableObject {
    @Published var managers: [Manager] = []
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var filteredManagers: [Manager] = []
    
    private let managerService = ManagerService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBindings()
    }
    
    private func setupBindings() {
        // Observe manager service changes reactively - this will auto-update when managers are added/removed
        managerService.$managers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedManagers in
                self?.managers = updatedManagers
            }
            .store(in: &cancellables)
        
        // Combine search text with managers for filtering
        Publishers.CombineLatest($managers, $searchText)
            .debounce(for: .milliseconds(100), scheduler: RunLoop.main)
            .map { managers, searchText -> [Manager] in
                if searchText.isEmpty {
                    return managers
                }
                
                return managers.filter { manager in
                    manager.fullName.localizedCaseInsensitiveContains(searchText) ||
                    manager.email.localizedCaseInsensitiveContains(searchText) ||
                    manager.managerID.contains(searchText) ||
                    manager.contact.contains(searchText)
                }
            }
            .assign(to: &$filteredManagers)
    }
    
    func loadManagers() {
        // Immediately sync with service
        managers = managerService.getAllManagers()
        // Update stats in background (non-blocking)
        managerService.refreshManagerStats()
    }
}

