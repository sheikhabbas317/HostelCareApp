import SwiftUI

struct SubmitComplaintView: View {
    @StateObject private var viewModel = SubmitComplaintViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State private var showingCategoryPicker = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Gradients.backgroundGradient
                    .edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Submit Complaint")
                                .font(AppTheme.Fonts.largeTitle)
                                .foregroundColor(.uiTextPrimary)
                            
                            Text("Report an issue or concern about your accommodation")
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(.uiTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, AppTheme.padding)
                        .padding(.top, AppTheme.Spacing.md)
                        
                        VStack(spacing: AppTheme.Spacing.lg) {
                            // Category Selection
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Category")
                                    .font(AppTheme.Fonts.caption)
                                    .foregroundColor(.uiTextSecondary)
                                
                                Button(action: {
                                    showingCategoryPicker = true
                                }) {
                                    HStack {
                                        Image(systemName: viewModel.selectedCategory.icon)
                                            .foregroundColor(.brandPrimary)
                                        
                                        Text(viewModel.selectedCategory.rawValue)
                                            .font(AppTheme.Fonts.body)
                                            .foregroundColor(.uiTextPrimary)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.uiTextSecondary)
                                    }
                                    .padding()
                                    .frame(height: AppTheme.inputHeight)
                                    .background(Color.uiSurface)
                                    .cornerRadius(AppTheme.cornerRadius)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                            .stroke(Color.uiBorder, lineWidth: 1)
                                    )
                                }
                            }
                            
                            // Title Field
                            CustomTextField(
                                title: "Title",
                                text: $viewModel.title,
                                icon: "text.bubble",
                                keyboardType: .default
                            )
                            
                            // Description Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .font(AppTheme.Fonts.caption)
                                    .foregroundColor(.uiTextSecondary)
                                
                                ZStack(alignment: .topLeading) {
                                    if viewModel.description.isEmpty {
                                        Text("Describe your complaint in detail...")
                                            .foregroundColor(.uiTextSecondary.opacity(0.5))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 16)
                                    }
                                    
                                    TextEditor(text: $viewModel.description)
                                        .font(AppTheme.Fonts.body)
                                        .frame(minHeight: 150)
                                        .padding(8)
                                }
                                .frame(minHeight: 150)
                                .background(Color.uiSurface)
                                .cornerRadius(AppTheme.cornerRadius)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                        .stroke(Color.uiBorder, lineWidth: 1)
                                )
                                
                                Text("\(viewModel.description.count) characters")
                                    .font(AppTheme.Fonts.caption2)
                                    .foregroundColor(.uiTextSecondary)
                            }
                            
                            // Image Picker
                            ImagePicker(selectedImage: $viewModel.selectedImage)
                            
                            // Anonymous Toggle
                            HStack {
                                Toggle(isOn: $viewModel.isAnonymous) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Submit Anonymously")
                                            .font(AppTheme.Fonts.bodyBold)
                                            .foregroundColor(.uiTextPrimary)
                                        
                                        Text("Your identity will be hidden from admins")
                                            .font(AppTheme.Fonts.caption2)
                                            .foregroundColor(.uiTextSecondary)
                                    }
                                }
                                .toggleStyle(SwitchToggleStyle(tint: .brandPrimary))
                            }
                            .padding()
                            .background(Color.uiSurface)
                            .cornerRadius(AppTheme.cornerRadius)
                            
                            // Error Message
                            if let error = viewModel.errorMessage {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.statusError)
                                    Text(error)
                                        .font(AppTheme.Fonts.caption)
                                        .foregroundColor(.statusError)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color.statusError.opacity(0.1))
                                .cornerRadius(AppTheme.cornerRadiusSmall)
                            }
                            
                            // Submit Button
                            PrimaryButton(
                                title: "Submit Complaint",
                                icon: "paperplane.fill",
                                isLoading: viewModel.isLoading
                            ) {
                                viewModel.submitComplaint()
                            }
                            .disabled(!viewModel.isValid || viewModel.isLoading)
                            .opacity(viewModel.isValid ? 1.0 : 0.6)
                        }
                        .padding(.horizontal, AppTheme.padding)
                    }
                    .padding(.bottom, AppTheme.paddingLarge)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.uiTextSecondary)
                }
            }
            .actionSheet(isPresented: $showingCategoryPicker) {
                ActionSheet(
                    title: Text("Select Category"),
                    buttons: ComplaintCategory.allCases.map { category in
                        .default(Text(category.rawValue)) {
                            viewModel.selectedCategory = category
                        }
                    } + [.cancel()]
                )
            }
            .alert(isPresented: $viewModel.isSubmitted) {
                Alert(
                    title: Text("Complaint Submitted"),
                    message: Text("Your complaint has been submitted successfully. You can track its status in the Complaints tab."),
                    dismissButton: .default(Text("OK")) {
                        // Refresh the complaint list by posting a notification
                        NotificationCenter.default.post(name: NSNotification.Name("ComplaintSubmitted"), object: nil)
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
    }
}

struct SubmitComplaintView_Previews: PreviewProvider {
    static var previews: some View {
        SubmitComplaintView()
    }
}

