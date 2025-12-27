import SwiftUI
import Combine

struct ManagerListView: View {
    @StateObject private var viewModel = ManagerListViewModel()
    @StateObject private var authService = AuthService.shared
    @State private var searchText = ""
    @State private var showingAddManager = false
    
    var isAdmin: Bool {
        authService.currentUser?.role == .admin
    }
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            if viewModel.isLoading && viewModel.managers.isEmpty {
                VStack(spacing: AppTheme.Spacing.md) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.brandPrimary)
                    Text("Loading managers...")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.uiTextSecondary)
                }
            } else {
                VStack(spacing: 0) {
                    // Search Bar
                    searchSection
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.md)
                    
                    // Managers List
                    if viewModel.filteredManagers.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppTheme.Spacing.md) {
                                ForEach(viewModel.filteredManagers) { manager in
                                    NavigationLink(destination: ManagerDetailView(managerID: manager.id, isAdmin: isAdmin)) {
                                        ManagerCardView(manager: manager)
                                            .padding(.horizontal, AppTheme.padding)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.vertical, AppTheme.Spacing.md)
                        }
                    }
                }
            }
        }
        .navigationTitle("Managers")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if isAdmin {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddManager = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.brandPrimary)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddManager) {
            AddManagerView()
        }
        .onAppear {
            viewModel.loadManagers()
        }
        .refreshable {
            viewModel.loadManagers()
        }
    }
    
    // MARK: - Search Section
    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.uiTextSecondary)
            
            TextField("Search managers...", text: $viewModel.searchText)
                .font(AppTheme.Fonts.body)
            
            if !viewModel.searchText.isEmpty {
                Button(action: {
                    viewModel.searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.uiTextSecondary)
                }
            }
        }
        .padding(AppTheme.paddingSmall)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadiusSmall)
        .shadow(color: AppTheme.Shadows.small, radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundColor(.uiTextSecondary.opacity(0.5))
            
            Text(viewModel.searchText.isEmpty ? "No managers yet" : "No managers found")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(.uiTextPrimary)
            
            Text(viewModel.searchText.isEmpty ? (isAdmin ? "Add a new manager to get started" : "Managers will appear here once they sign up") : "Try adjusting your search")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.paddingLarge)
            
            if isAdmin && viewModel.searchText.isEmpty {
                Button(action: {
                    showingAddManager = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Manager")
                    }
                    .font(AppTheme.Fonts.button)
                    .foregroundColor(.white)
                    .padding(.horizontal, AppTheme.paddingLarge)
                    .padding(.vertical, AppTheme.paddingSmall)
                    .background(AppTheme.Gradients.primaryGradient)
                    .cornerRadius(AppTheme.cornerRadius)
                }
                .padding(.top, AppTheme.Spacing.md)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppTheme.paddingLarge)
    }
}

// MARK: - Manager Card View
struct ManagerCardView: View {
    let manager: Manager
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Avatar
            ZStack {
                Circle()
                    .fill(AppTheme.Gradients.primaryGradient)
                    .frame(width: 60, height: 60)
                
                Text(manager.initials)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(manager.fullName)
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(.uiTextPrimary)
                
                HStack(spacing: AppTheme.Spacing.sm) {
                    Label(manager.managerID, systemImage: "key.fill")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.brandPrimary)
                    
                    Text("•")
                        .foregroundColor(.uiTextSecondary)
                    
                    Label("\(manager.complaintsSolved) solved", systemImage: "checkmark.circle.fill")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.statusSuccess)
                }
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.uiTextSecondary)
        }
        .padding(AppTheme.padding)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
}

struct ManagerListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ManagerListView()
        }
    }
}

