import SwiftUI

struct DemoOrderRow: View {
    let order: Order
    let plan: Plan?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text((plan?.assetType ?? "CRYPTO").uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundColor(AppTheme.primary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(4)

                Text(plan?.assetName ?? "Unknown")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)

                HStack(spacing: 8) {
                    Text(formatDate(order.datetime))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                    Text(formatTime(order.datetime))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 16) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Units")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text("\(order.amount)")
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Price")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(order.price, currency: plan?.cycleCurrency ?? "USD"))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Cost")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(order.cost, currency: plan?.cycleCurrency ?? "USD"))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.primary)
                    }
                }
            }
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    private func formatCurrency(_ amount: Decimal, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")

        if let formatted = formatter.string(from: amount as NSDecimalNumber) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
