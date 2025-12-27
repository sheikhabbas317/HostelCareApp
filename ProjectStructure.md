# HostelCareApp - MVVM Project Structure

This document outlines the file structure for the HostelCareApp, designed with MVVM architecture and the specified requirements.

## 1. App Lifecycle & Configuration
*   **`App/`**
    *   `HostelCareAppApp.swift` - Entry point, Firebase configuration.
    *   `DependencyContainer.swift` - (Optional) Dependency injection setup.

## 2. Core (Shared Resources)
*   **`Core/`**
    *   **`Constants/`**
        *   `AppConstants.swift` - Strings, configuration values.
    *   **`Extensions/`**
        *   `Date+Extensions.swift` - Date formatting for timestamps.
        *   `Color+Extensions.swift` - App theme colors.
        *   `View+Extensions.swift` - Common view modifiers.
    *   **`Utilities/`**
        *   `SessionManager.swift` - Managing current user session state.
    *   **`Theme/`**
        *   `AppTheme.swift` - Fonts and centralized styling.

## 3. Models (Data Structures)
*   **`Models/`**
    *   `User.swift` - `struct User`: id, role (resident/admin), hostelLocation, isAnonymous (preference).
    *   `Complaint.swift` - `struct Complaint`: id, category, description, imageURL, timestamp, userID, status, isAnonymous (for specific post).
    *   `AdminNote.swift` - `struct AdminNote`: complaintID, assignedStaffMember, comments, updateTimestamp.
    *   `ComplaintStatus.swift` - `enum ComplaintStatus`: submitted, underReview, assigned, inProgress, resolved.
    *   `ComplaintCategory.swift` - `enum ComplaintCategory`: maintenance, cleanliness, water, security, etc.

## 4. Services (Backend & Data Logic)
*   **`Services/`**
    *   `AuthService.swift` - Firebase Authentication (Login, SignUp, SignOut, Role fetching).
    *   `ComplaintService.swift` - Firestore operations (Create, Read, Update complaints).
    *   `StorageService.swift` - Firebase Storage (Image upload/download).
    *   `UserService.swift` - Firestore operations for User profiles.

## 5. ViewModels (Business Logic & State)
*   **`ViewModels/`**
    *   **`Auth/`**
        *   `LoginViewModel.swift` - Handle login logic, validation.
        *   `SignUpViewModel.swift` - Handle registration, validation.
    *   **`Complaint/`**
        *   `SubmitComplaintViewModel.swift` - Form handling, image selection, upload logic.
        *   `ComplaintListViewModel.swift` - Fetching complaints, filtering by category/status.
        *   `ComplaintDetailViewModel.swift` - Managing single complaint view, status updates (for admin).
    *   **`Admin/`**
        *   `AdminDashboardViewModel.swift` - Admin specific logic, sorting, overview stats.

## 6. Views (UI Components)
*   **`Views/`**
    *   **`Root/`**
        *   `ContentView.swift` - Root view switching between Auth and Main App based on session.
        *   `MainTabView.swift` - Tab navigation for residents.
    *   **`Auth/`**
        *   `LoginView.swift`
        *   `SignUpView.swift`
    *   **`Complaint/`**
        *   `SubmitComplaintView.swift` - Form with inputs and image picker.
        *   `ComplaintListView.swift` - List of complaints (Resident view).
        *   `ComplaintDetailView.swift` - Detailed view with status and admin notes.
    *   **`Admin/`**
        *   `AdminDashboardView.swift` - Admin overview.
        *   `AdminComplaintListView.swift` - Admin version of list (shows all).
        *   `AdminComplaintDetailView.swift` - Editable view for status and notes.
    *   **`Components/`**
        *   `CustomTextField.swift`
        *   `PrimaryButton.swift`
        *   `StatusBadge.swift` - Visual indicator for ticket status.
        *   `ImagePicker.swift` - Wrapper for UIImagePickerController or PHPicker.
        *   `ComplaintCardView.swift` - Reusable row/card for lists.

## 7. Preview Content (Optional)
*   **`Preview Content/`**
    *   `MockData.swift` - Static data for SwiftUI previews.
