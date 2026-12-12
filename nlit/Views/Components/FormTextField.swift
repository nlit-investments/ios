import SwiftUI

struct FormTextField: View {
    @EnvironmentObject private var appState: AppState

    let title: String
    let placeholder: String
    @Binding var text: String
    @Binding var error: String?
    let keyboardType: UIKeyboardType
    let autocapitalization: UITextAutocapitalizationType
    let isSecure: Bool
    @Binding var showSecure: Bool
    let icon: String?
    let onValidate: () -> Void

    @FocusState private var isFocused: Bool

    init(
        title: String,
        placeholder: String,
        text: Binding<String>,
        error: Binding<String?>,
        keyboardType: UIKeyboardType = .default,
        autocapitalization: UITextAutocapitalizationType = .sentences,
        isSecure: Bool = false,
        showSecure: Binding<Bool> = .constant(false),
        icon: String? = nil,
        onValidate: @escaping () -> Void = {}
    ) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self._error = error
        self.keyboardType = keyboardType
        self.autocapitalization = autocapitalization
        self.isSecure = isSecure
        self._showSecure = showSecure
        self.icon = icon
        self.onValidate = onValidate
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacingSmall) {
            Text(appState.localized(title))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: AppTheme.spacingSmall) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .frame(width: 20)
                }

                ZStack(alignment: .leading) {
                    if text.isEmpty {
                        Text(appState.localized(placeholder))
                            .foregroundColor(AppTheme.textTertiary)
                            .font(.body)
                    }
                    if isSecure && !showSecure {
                        SecureField("", text: $text)
                            .textContentType(isSecure ? .password : .none)
                            .keyboardType(keyboardType)
                            .autocapitalization(autocapitalization)
                            .autocorrectionDisabled()
                            .focused($isFocused)
                            .onChange(of: text) { _, _ in onValidate() }
                            .font(.body)
                            .foregroundColor(AppTheme.textPrimary)
                    } else {
                        TextField("", text: $text)
                            .textContentType(contentType)
                            .keyboardType(keyboardType)
                            .autocapitalization(autocapitalization)
                            .autocorrectionDisabled(keyboardType == .emailAddress)
                            .focused($isFocused)
                            .onChange(of: text) { _, _ in onValidate() }
                            .font(.body)
                            .foregroundColor(AppTheme.textPrimary)
                    }
                }

                if isSecure {
                    Button(action: { showSecure.toggle() }) {
                        Image(systemName: showSecure ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(AppTheme.textTertiary)
                            .frame(width: 20)
                    }
                    .buttonStyle(.plain)
                }

                if error != nil {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundColor(AppTheme.error)
                        .frame(width: 20)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                    .fill(AppTheme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.15), value: error != nil)

            if let error = error {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption)
                    Text(appState.localized(error))
                        .font(.caption.weight(.medium))
                }
                .foregroundColor(AppTheme.error)
                .padding(.horizontal, 2)
            }
        }
    }

    private var contentType: UITextContentType? {
        if keyboardType == .emailAddress { return .emailAddress }
        if isSecure { return .password }
        return nil
    }

    private var iconColor: Color {
        if error != nil { return AppTheme.error }
        if isFocused { return AppTheme.primary }
        return AppTheme.textTertiary
    }

    private var borderColor: Color {
        if error != nil { return AppTheme.error }
        if isFocused { return AppTheme.borderFocused }
        return AppTheme.border
    }

    private var borderWidth: CGFloat {
        if isFocused || error != nil { return 1.5 }
        return 1
    }
}
