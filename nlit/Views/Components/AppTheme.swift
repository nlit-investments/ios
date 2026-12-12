import Foundation
import SwiftUI

struct AppTheme {
    // Colors that are the same in both modes
    static let primary = Color(red: 37.0/255.0, green: 99.0/255.0, blue: 235.0/255.0)
    static let primaryDark = Color(red: 29.0/255.0, green: 78.0/255.0, blue: 216.0/255.0)
    static let primaryLight = Color(red: 219.0/255.0, green: 234.0/255.0, blue: 254.0/255.0)

    static let error = Color(red: 0.90, green: 0.27, blue: 0.37)
    static let success = Color(red: 0.12, green: 0.75, blue: 0.45)
    static let warning = Color(red: 0.95, green: 0.68, blue: 0.15)

    // Layout constants (same in both modes)
    static let cornerRadius: CGFloat = 12
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusLarge: CGFloat = 20

    static let shadowColor = Color(red: 0.13, green: 0.17, blue: 0.40).opacity(0.08)
    static let shadowRadius: CGFloat = 16
    static let shadowY: CGFloat = 8

    static let padding: CGFloat = 24
    static let spacing: CGFloat = 16
    static let spacingSmall: CGFloat = 8
    static let spacingLarge: CGFloat = 32
}

extension AppTheme {
    // Dynamic colors that adapt to color scheme
    static let background = Color(.systemGroupedBackground)
    static let surface = Color(.secondarySystemGroupedBackground)
    static let surfaceSecondary = Color(.tertiarySystemGroupedBackground)

    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textTertiary = Color.secondary.opacity(0.7)

    static let border = Color(.separator)
    static let borderFocused = primary
}

extension Color {
    init(_ colorName: ColorName) {
        switch colorName {
        case .red:
            self = AppTheme.error
        case .orange:
            self = AppTheme.warning
        case .yellow:
            self = Color(red: 0.98, green: 0.82, blue: 0.20)
        case .green:
            self = AppTheme.success
        }
    }
}

extension AppTheme {
    /// Returns the appropriate text color for a monetary amount.
    /// - Parameter amount: The monetary amount to evaluate
    /// - Returns: White for positive amounts, success color for zero, error color for negative
    static func getMoneyNumberTextColor(amount: Decimal) -> Color {
        if amount > 0 {
            return .white
        } else if amount == 0 {
            return success
        } else {
            return error
        }
    }

    /// Returns the appropriate color for a to-be-spent badge in plan cards.
    /// - Parameter amount: The monetary amount to evaluate
    /// - Returns: Primary color for positive amounts, success color for zero, error color for negative
    static func getToBeSpentBadgeColor(amount: Decimal) -> Color {
        if amount > 0 {
            return primary
        } else if amount == 0 {
            return success
        } else {
            return error
        }
    }

    /// Formats a unit amount (e.g. BTC) with up to 8 decimal places, trimming trailing zeros.
    static func formatUnits(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 8
        formatter.roundingMode = .halfUp
        return formatter.string(from: amount as NSDecimalNumber) ?? "0"
    }
}
