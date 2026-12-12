import SwiftUI

struct DemoView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = DemoViewModel()
    @State private var showLoginToast = false

    private var maxSpendingCNY: Decimal {
        viewModel.maxSpendingUSD * Decimal(string: "7.2")!
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .top, spacing: 0) {
                                metricItem(label: "Active", value: "\(viewModel.plans.filter { !$0.positionClosed }.count)")
                                Spacer()
                                metricItem(label: "Closed", value: "\(viewModel.plans.filter { $0.positionClosed }.count)")
                                Spacer()
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(formatCurrency(maxSpendingCNY, currency: "CNY"))
                                        .font(.title3.weight(.bold))
                                        .foregroundColor(.white)
                                    HStack(spacing: 4) {
                                        Text(formatCurrency(viewModel.maxSpendingUSD, currency: "USD"))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.white.opacity(0.92))
                                        Button {
                                            showLoginToast = true
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                                showLoginToast = false
                                            }
                                        } label: {
                                            Image(systemName: "questionmark.circle")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(.white.opacity(0.85))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    Text("Max spending on a plan")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.primary, AppTheme.primaryDark],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(color: AppTheme.primary.opacity(0.3), radius: 24, x: 0, y: 12)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }

                Section("Plans") {
                    ForEach(viewModel.plans) { plan in
                        PlanRow(plan: plan, orderStats: viewModel.planOrderStats[plan.id])
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }

                Section("Orders") {
                    ForEach(viewModel.orders) { order in
                        DemoOrderRow(order: order, plan: viewModel.getPlan(for: order))
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }

                if showLoginToast {
                    Text("login to see this content")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.black.opacity(0.82))
                        .clipShape(Capsule())
                        .padding(.bottom, 24)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: showLoginToast)
        }
    }

    private func metricItem(label: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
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
}

struct DemoView_Previews: PreviewProvider {
    static var previews: some View {
        DemoView()
            .environmentObject(AppState.shared)
    }
}
