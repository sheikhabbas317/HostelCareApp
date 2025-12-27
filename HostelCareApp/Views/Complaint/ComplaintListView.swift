import SwiftUI
import Combine

struct ComplaintListView: View {
    @StateObject private var viewModel = ComplaintListViewModel()
    @State private var showingFilters = false
    @State private var showingSubmitComplaint = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                AppTheme.Gradients.backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                
                if viewModel.isLoading && viewModel.complaints.isEmpty {
                    VStack(spacing: AppTheme.Spacing.md) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.brandPrimary)
                        Text("Loading complaints...")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(.uiTextSecondary)
                    }
                } else {
                    VStack(spacing: 0) {
                        // Stats Cards
                        if !viewModel.complaints.isEmpty {
                            statsSection
                                .padding(.top, AppTheme.Spacing.sm)
                                .padding(.bottom, AppTheme.Spacing.sm)
                        }
                        
                        // Search Bar
                        searchSection
                            .padding(.horizontal, AppTheme.padding)
                            .padding(.top, AppTheme.Spacing.md)
                        
                        // Quick Filter Buttons
                        if !viewModel.complaints.isEmpty {
                            quickFilterSection
                                .padding(.horizontal, AppTheme.padding)
                                .padding(.top, AppTheme.Spacing.md)
                        }
                        
                        // Filter Chips
                        if viewModel.hasActiveFilters {
                            filterChipsSection
                                .padding(.horizontal, AppTheme.padding)
                                .padding(.top, AppTheme.Spacing.sm)
                        }
                        
                        // Complaints List
                        if viewModel.filteredComplaints.isEmpty && !viewModel.isLoading {
                            emptyStateView
                        } else if !viewModel.filteredComplaints.isEmpty {
                            ScrollView {
                                LazyVStack(spacing: AppTheme.Spacing.md) {
                                    // Results count
                                    if viewModel.hasActiveFilters {
                                        HStack {
                                            Text("\(viewModel.filteredComplaints.count) result\(viewModel.filteredComplaints.count == 1 ? "" : "s")")
                                                .font(AppTheme.Fonts.caption)
                                                .foregroundColor(.uiTextSecondary)
                                            Spacer()
                                        }
                                        .padding(.horizontal, AppTheme.padding)
                                    }
                                    
                                    ForEach(viewModel.filteredComplaints) { complaint in
                                        NavigationLink(destination: ComplaintDetailView(complaintID: complaint.id)) {
                                            ComplaintCardView(
                                                complaint: complaint,
                                                showUserInfo: viewModel.userRole == .admin || viewModel.userRole == .staff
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
            .navigationTitle("Complaints")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: {
                            showingFilters = true
                        }) {
                            Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                                .font(.title3)
                                .foregroundColor(.brandPrimary)
                        }
                        
                        Button(action: { showingSubmitComplaint = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.brandPrimary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSubmitComplaint) {
                SubmitComplaintView()
            }
            .sheet(isPresented: $showingFilters) {
                FilterSheetView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadComplaints()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ComplaintSubmitted"))) { _ in
                viewModel.loadComplaints()
            }
            .refreshable {
                viewModel.loadComplaints()
            }
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.md) {
                EnhancedStatCard(
                    title: "Total",
                    value: "\(viewModel.stats.total)",
                    color: .brandPrimary,
                    icon: "list.bullet.rectangle",
                    gradient: AppTheme.Gradients.primaryGradient
                )
                
                EnhancedStatCard(
                    title: "Pending",
                    value: "\(viewModel.stats.submitted)",
                    color: .statusWarning,
                    icon: "clock.fill",
                    gradient: LinearGradient(
                        colors: [.statusWarning, .statusWarning.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                EnhancedStatCard(
                    title: "Active",
                    value: "\(viewModel.stats.inProgress)",
                    color: .statusInfo,
                    icon: "arrow.triangle.2.circlepath",
                    gradient: LinearGradient(
                        colors: [.statusInfo, .statusInfo.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                EnhancedStatCard(
                    title: "Resolved",
                    value: "\(viewModel.stats.resolved)",
                    color: .statusSuccess,
                    icon: "checkmark.circle.fill",
                    gradient: AppTheme.Gradients.successGradient
                )
            }
            .padding(.horizontal, AppTheme.padding)
        }
    }
    
    // MARK: - Quick Filter Section
    private var quickFilterSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Quick Filters")
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.uiTextSecondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    QuickFilterButton(
                        title: "All",
                        isSelected: viewModel.selectedStatus == nil && viewModel.selectedCategory == nil,
                        color: .brandPrimary
                    ) {
                        viewModel.clearFilters()
                    }
                    
                    QuickFilterButton(
                        title: "Pending",
                        isSelected: viewModel.selectedStatus == .submitted,
                        color: .statusWarning
                    ) {
                        viewModel.selectedStatus = .submitted
                        viewModel.selectedCategory = nil
                    }
                    
                    QuickFilterButton(
                        title: "In Progress",
                        isSelected: viewModel.selectedStatus == .inProgress,
                        color: .statusInfo
                    ) {
                        viewModel.selectedStatus = .inProgress
                        viewModel.selectedCategory = nil
                    }
                    
                    QuickFilterButton(
                        title: "Resolved",
                        isSelected: viewModel.selectedStatus == .resolved,
                        color: .statusSuccess
                    ) {
                        viewModel.selectedStatus = .resolved
                        viewModel.selectedCategory = nil
                    }
                }
            }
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
            
            Text(viewModel.hasActiveFilters ? "Try adjusting your filters" : "Submit your first complaint to get started")
                .font(AppTheme.Fonts.body)
                .foregroundColor(.uiTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.paddingLarge)
            
            if !viewModel.hasActiveFilters && viewModel.complaints.isEmpty {
                Button(action: { showingSubmitComplaint = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Submit Complaint")
                    }
                    .font(AppTheme.Fonts.button)
                    .foregroundColor(.white)
                    .padding(.horizontal, AppTheme.paddingLarge)
                    .padding(.vertical, AppTheme.paddingSmall)
                    .background(AppTheme.Gradients.primaryGradient)
                    .cornerRadius(AppTheme.cornerRadius)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppTheme.paddingLarge)
        .padding(.bottom, AppTheme.paddingLarge)
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(AppTheme.Fonts.title)
                .foregroundColor(.uiTextPrimary)
            
            Text(title)
                .font(AppTheme.Fonts.caption2)
                .foregroundColor(.uiTextSecondary)
        }
        .padding(AppTheme.padding)
        .frame(width: 140)
        .background(Color.uiSurface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.Shadows.card, radius: 6, x: 0, y: 2)
    }
}

// MARK: - Enhanced Stat Card
struct EnhancedStatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    let gradient: LinearGradient
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }
            
            Text(value)
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(.white)
            
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(AppTheme.padding)
        .frame(width: 160, height: 120)
        .background(gradient)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Quick Filter Button
struct QuickFilterButton: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTheme.Fonts.bodyBold)
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, AppTheme.padding)
                .padding(.vertical, AppTheme.paddingSmall)
                .background(isSelected ? color : Color.uiSurface)
                .cornerRadius(AppTheme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .stroke(isSelected ? Color.clear : color, lineWidth: 1.5)
                )
                .shadow(color: isSelected ? color.opacity(0.3) : Color.clear, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FilterChip: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(AppTheme.Fonts.caption)
            Button(action: action) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.brandPrimary.opacity(0.1))
        .foregroundColor(.brandPrimary)
        .cornerRadius(AppTheme.cornerRadiusSmall)
    }
}

struct FilterSheetView: View {
    @ObservedObject var viewModel: ComplaintListViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var tempSelectedStatusIndex: Int = 0
    @State private var tempSelectedCategoryIndex: Int = 0
    
    private var statusOptions: [ComplaintStatus?] {
        [nil] + ComplaintStatus.allCases
    }
    
    private var categoryOptions: [ComplaintCategory?] {
        [nil] + ComplaintCategory.allCases
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Filter by Status")) {
                    Picker("Status", selection: $tempSelectedStatusIndex) {
                        ForEach(0..<statusOptions.count, id: \.self) { index in
                            Text(statusOptions[index]?.rawValue ?? "All")
                                .tag(index)
                        }
                    }
                }
                
                Section(header: Text("Filter by Category")) {
                    Picker("Category", selection: $tempSelectedCategoryIndex) {
                        ForEach(0..<categoryOptions.count, id: \.self) { index in
                            Text(categoryOptions[index]?.rawValue ?? "All")
                                .tag(index)
                        }
                    }
                }
                
                Section {
                    Button(action: {
                        viewModel.clearFilters()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Clear All Filters")
                            .foregroundColor(.statusError)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        viewModel.selectedStatus = statusOptions[tempSelectedStatusIndex]
                        viewModel.selectedCategory = categoryOptions[tempSelectedCategoryIndex]
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .onAppear {
                // Initialize indices based on current selections
                if let currentStatus = viewModel.selectedStatus,
                   let index = statusOptions.firstIndex(of: currentStatus) {
                    tempSelectedStatusIndex = index
                } else {
                    tempSelectedStatusIndex = 0
                }
                
                if let currentCategory = viewModel.selectedCategory,
                   let index = categoryOptions.firstIndex(of: currentCategory) {
                    tempSelectedCategoryIndex = index
                } else {
                    tempSelectedCategoryIndex = 0
                }
            }
        }
    }
}

