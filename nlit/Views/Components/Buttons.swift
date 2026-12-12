import SwiftUI

struct PrimaryButton: View {
    let title: String
    let isLoading: Bool
    let enabled: Bool
    let action: () -> Void
    var icon: String? = nil

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.spacingSmall) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                }
                if let icon = icon, !isLoading {
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                }
                Text(title)
                    .font(.headline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(AppTheme.cornerRadius)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: enabled)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }

    private var backgroundColor: Color {
        if !enabled { return AppTheme.primary.opacity(0.4) }
        return AppTheme.primary
    }

    private var foregroundColor: Color {
        if !enabled { return .white.opacity(0.7) }
        return .white
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var icon: String? = nil

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.spacingSmall) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                }
                Text(title)
                    .font(.headline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(AppTheme.surface)
            .foregroundColor(AppTheme.primary)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(AppTheme.primary, lineWidth: 1.5)
            )
            .cornerRadius(AppTheme.cornerRadius)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct TextDivider: View {
    let text: String

    var body: some View {
        HStack(spacing: AppTheme.spacing) {
            Rectangle()
                .fill(AppTheme.border)
                .frame(height: 1)
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textTertiary)
                .lineLimit(1)
                .fixedSize()
            Rectangle()
                .fill(AppTheme.border)
                .frame(height: 1)
        }
    }
}

struct SocialLoginButton: View {
    let provider: String
    let iconName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 20, weight: .medium))
                Text("\(provider)")
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 20)
            .background(AppTheme.surface)
            .foregroundColor(AppTheme.textPrimary)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(AppTheme.border, lineWidth: 1.5)
            )
            .cornerRadius(AppTheme.cornerRadius)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct AlertBanner: View {
    @EnvironmentObject private var appState: AppState

    enum BannerType {
        case error
        case success
        case warning
    }

    let type: BannerType
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.spacingSmall) {
            Image(systemName: iconName)
                .font(.headline)
            Text(appState.localized(message))
                .font(.subheadline.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(backgroundColor)
        .cornerRadius(AppTheme.cornerRadiusSmall)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private var iconName: String {
        switch type {
        case .error: return "xmark.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }

    private var backgroundColor: Color {
        switch type {
        case .error: return AppTheme.error.opacity(0.08)
        case .success: return AppTheme.success.opacity(0.08)
        case .warning: return AppTheme.warning.opacity(0.08)
        }
    }

    private var borderColor: Color {
        switch type {
        case .error: return AppTheme.error.opacity(0.25)
        case .success: return AppTheme.success.opacity(0.25)
        case .warning: return AppTheme.warning.opacity(0.25)
        }
    }
}
