import SwiftUI

struct MainTabView: View {
    @StateObject private var authService = AuthService.shared
    
    var isAdmin: Bool {
        authService.currentUser?.role == .admin || authService.currentUser?.role == .staff
    }
    
    var body: some View {
        TabView {
            // Dashboard Tab
            if isAdmin {
                NavigationView {
                    AdminDashboardView()
                }
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
            } else {
                NavigationView {
                    ResidentDashboardView()
                }
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            }
            
            // Complaints Tab
            NavigationView {
                if isAdmin {
                    AdminComplaintListView()
                } else {
                    ComplaintListView()
                }
            }
            .tabItem {
                Label("Complaints", systemImage: "list.bullet.rectangle.portrait.fill")
            }
            
            // Profile Tab
            NavigationView {
                ProfileView()
            }
            .tabItem {
                Label("Profile", systemImage: "person.crop.circle.fill")
            }
        }
        .accentColor(.brandPrimary)
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
