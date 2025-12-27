import SwiftUI

struct CustomTextField: View {
    var title: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var placeholder: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.uiTextSecondary)
            
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(.brandPrimary)
                        .frame(width: 20)
                }
                
                if isSecure {
                    SecureField(placeholder.isEmpty ? title : placeholder, text: $text)
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.uiTextPrimary)
                } else {
                    TextField(placeholder.isEmpty ? title : placeholder, text: $text)
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.uiTextPrimary)
                        .keyboardType(keyboardType)
                        .autocapitalization(keyboardType == .emailAddress ? .none : .words)
                        .disableAutocorrection(keyboardType == .emailAddress)
                }
            }
            .padding(.horizontal, AppTheme.padding)
            .frame(height: AppTheme.inputHeight)
            .background(Color.uiSurface)
            .cornerRadius(AppTheme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(text.isEmpty ? Color.uiBorder : Color.brandPrimary.opacity(0.3), lineWidth: 1.5)
            )
            .animation(.easeInOut(duration: 0.2), value: text.isEmpty)
        }
    }
}

struct CustomTextField_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.uiBackground
            CustomTextField(title: "Email", text: .constant(""), icon: "envelope")
                .padding()
        }
    }
}
