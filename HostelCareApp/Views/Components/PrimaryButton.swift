import SwiftUI

struct PrimaryButton: View {
    var title: String
    var icon: String? = nil
    var backgroundColor: Color = .brandPrimary
    var isLoading: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(AppTheme.Fonts.button)
                    }
                    Text(title)
                        .font(AppTheme.Fonts.button)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: AppTheme.buttonHeight)
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: backgroundColor.opacity(0.3), radius: 5, x: 0, y: 3)
        }
        .disabled(isLoading)
    }
}

struct PrimaryButton_Previews: PreviewProvider {
    static var previews: some View {
        PrimaryButton(title: "Sign In", icon: "arrow.right", action: {})
            .padding()
    }
}
