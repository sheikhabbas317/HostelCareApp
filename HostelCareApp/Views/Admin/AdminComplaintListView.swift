import SwiftUI

struct AdminComplaintListView: View {
    @StateObject private var viewModel = ComplaintListViewModel()
    @State private var showingFilters = false
    
    var body: some View {
        ZStack {
            AppTheme.Gradients.backgroundGradient
                .edgesIgnoringSafeArea(.all)
            
            if viewModel.isLoading && viewModel.complaints.isEmpty {
                ProgressView()
                    .scaleEffect(1.5)
            } else {
                VStack(spacing: 0) {
                    // Search Bar
                    searchSection
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.md)
                    
                    // Filter Chips
                    if viewModel.hasActiveFilters {
                        filterChipsSection
                            .padding(.horizontal, AppTheme.padding)
                            .padding(.top, AppTheme.Spacing.sm)
                    }
                    
                    // Complaints List
                    if viewModel.filteredComplaints.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppTheme.Spacing.md) {
                                ForEach(viewModel.filteredComplaints) { complaint in
                                    NavigationLink(destination: AdminComplaintDetailView(complaintID: complaint.id)) {
                                        ComplaintCardView(
                                            complaint: complaint,
                                            showUserInfo: true
                                        )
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
        .navigationTitle("All Complaints")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingFilters = true
                }) {
                    Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.title3)
                        .foregroundColor(.brandPrimary)
                }
            }
        }
        .sheet(isPresented: $showingFilters) {
            FilterSheetView(viewModel: viewModel)
        }
        .onAppear {
            viewModel.loadComplaints()
        }
    }
    
    // MARK: - Search Section
    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.uiTextSecondary)
            
            TextField("Search complaints...", text: $viewModel.searchText)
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
    
    // MARK: - Filter Chips
    private var filterChipsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                if viewModel.selectedStatus != nil {
                    FilterChip(
                        title: "Status: \(viewModel.selectedStatus!.rawValue)",
                        action: { viewModel.selectedStatus = nil }
                    )
                }
                
                if viewModel.selectedCategory != nil {
                    FilterChip(
                        title: "Category: \(viewModel.selectedCategory!.rawValue)",
                        action: { viewModel.selectedCategory = nil }
                    )
                }
                
                Button(action: {
                    viewModel.clearFilters()
                }) {
                    Text("Clear All")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.statusError)
                }
            }
            .padding(.horizontal, AppTheme.padding)
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundColor(.uiTextSecondary.opacity(0.5))
            
            Text(viewModel.hasActiveFilters ? "No complaints found" : "No complaints yet")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(.uiTextPrimary)
            
            Text(viewModel.hasActiveFilters ? "Try adjusting your filters" : "All complaints will appear here")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.paddingLarge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 100)
    }
}

struct AdminComplaintListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            AdminComplaintListView()
        }
    }
}

