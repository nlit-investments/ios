import SwiftUI

struct OrdersView: View {
    @StateObject private var viewModel = OrdersViewModel()
    @State private var showCreateOrderModal: Bool = false
    @State private var editingOrder: Order? = nil

    var body: some View {
        NavigationStack {
            OrdersContentView(viewModel: viewModel, onEditOrder: { order in
                editingOrder = order
                showCreateOrderModal = true
            })
                .navigationTitle("Orders")
                .searchable(
                    text: $viewModel.searchText,
                    prompt: "Search orders"
                )
                .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.fetchOrders()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        editingOrder = nil
                        showCreateOrderModal = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.caption.weight(.bold))
                        }
                        .foregroundColor(AppTheme.primary)
                    }
                }
            }
            .sheet(isPresented: $showCreateOrderModal) {
                CreateOrderView(editingOrder: editingOrder)
            }
            .onReceive(NotificationCenter.default.publisher(for: .createOrderSuccess)) { _ in
                Task {
                    await viewModel.fetchOrders()
                }
            }
            .onChange(of: showCreateOrderModal) { newValue in
                if !newValue {
                    editingOrder = nil
                }
            }
        }
    }
}

// MARK: - Orders Content

private struct OrdersContentView: View {
    @ObservedObject var viewModel: OrdersViewModel
    var onEditOrder: (Order) -> Void = { _ in }

    // IMPORTANT:
    // This view is BELOW .searchable(), so isSearching works correctly.
    @Environment(\.isSearching) private var isSearching

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
            } else if viewModel.filteredOrders.isEmpty {
                EmptyStateView(
                    icon: "bag",
                    title: viewModel.searchText.isEmpty
                        ? "No Orders Yet"
                        : "No Results",
                    message: viewModel.searchText.isEmpty
                        ? "Your orders will appear here once you start investing"
                        : "Try a different search term"
                )
            } else {
                ordersList
            }
        }
    }

    private var ordersList: some View {
        List {
            if !isSearching {
                summaryCards
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top)
                                .combined(with: .opacity),
                            removal: .move(edge: .top)
                                .combined(with: .opacity)
                        )
                    )
            }

            Section("All Orders") {
                    ForEach(viewModel.filteredOrders) { order in
                        OrderRow(
                            order: order,
                            plan: viewModel.getPlan(for: order),
                            onTap: {
                                onEditOrder(order)
                            },
                            showCardStyle: false,
                            onEdit: {
                                onEditOrder(order)
                            }
                        )
                    }
            }
        }
        .listStyle(.insetGrouped)
        .animation(
            .easeInOut(duration: 0.25),
            value: isSearching
        )
    }

    // MARK: - Summary Cards

    private var summaryCards: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 0) {
                summaryCard(
                    title: "Total orders",
                    value: "\(viewModel.totalOrders)"
                )
                Spacer()
                summaryCard(
                    title: "Tracked plans",
                    value: "\(viewModel.trackedPlans)"
                )
                Spacer()
                summaryCard(
                    title: "Open plans available",
                    value: "\(viewModel.openPlansAvailable)"
                )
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
        }
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .padding(.top, 16)
    }

    private func summaryCard(
        title: LocalizedStringKey,
        value: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
    }

    // MARK: - Currency

    private func formatCurrency(_ amount: Decimal, currency: String = "USD") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")

        if let formatted = formatter.string(
            from: amount as NSDecimalNumber
        ) {
            return "\(formatted) \(currency)"
        }

        return "\(amount) \(currency)"
    }
}

// MARK: - Order Row

struct OrderRow: View {
    let order: Order
    let plan: Plan?
    let onTap: () -> Void
    let showCardStyle: Bool
    var onEdit: (() -> Void)? = nil

    @State private var isPressed: Bool = false

    @ViewBuilder
    private var rowContent: some View {
        HStack(spacing: 12) {
            VStack(
                alignment: .leading,
                spacing: 4
            ) {
                Text(
                    (plan?.assetType ?? "CRYPTO").uppercased()
                )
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

            VStack(
                alignment: .trailing,
                spacing: 4
            ) {
                HStack(spacing: 16) {
                    VStack(
                        alignment: .trailing,
                        spacing: 2
                    ) {
                        Text("Units")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)

                        Text("\(order.amount)")
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(
                        alignment: .trailing,
                        spacing: 2
                    ) {
                        Text("Price")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)

                        Text(formatCurrency(order.price, currency: plan?.cycleCurrency ?? "USD"))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(
                        alignment: .trailing,
                        spacing: 2
                    ) {
                        Text("Cost")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)

                        Text(formatCurrency(order.cost, currency: plan?.cycleCurrency ?? "USD"))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppTheme.primary)
                    }
                }
            }

            if let onEdit {
                Button(action: onEdit) {
                    Image(systemName: "pencil.circle")
                        .font(.title3)
                        .foregroundColor(AppTheme.primary)
                }
                .buttonStyle(.plain)
            }
        }
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
    }

    var body: some View {
        let pressGesture = DragGesture(minimumDistance: 0)
            .onChanged { _ in
                isPressed = true
            }
            .onEnded { _ in
                isPressed = false
                onTap()
            }

        if showCardStyle {
            rowContent
                .padding(16)
                .background(AppTheme.surface)
                .cornerRadius(AppTheme.cornerRadius)
                .overlay(
                    RoundedRectangle(
                        cornerRadius: AppTheme.cornerRadius
                    )
                    .stroke(
                        AppTheme.border,
                        lineWidth: 1
                    )
                )
                .contentShape(Rectangle())
                .gesture(pressGesture)
        } else {
            rowContent
                .contentShape(Rectangle())
                .gesture(pressGesture)
        }
    }

    // MARK: - Currency

    private func formatCurrency(_ amount: Decimal, currency: String = "USD") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")

        if let formatted = formatter.string(
            from: amount as NSDecimalNumber
        ) {
            return "\(formatted) \(currency)"
        }

        return "\(amount) \(currency)"
    }

    // MARK: - Date

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.locale = Locale(identifier: "en_US")

        return formatter.string(from: date)
    }

    // MARK: - Time

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "en_US")

        return formatter.string(from: date)
    }
}

// MARK: - Previews

struct OrdersView_Previews: PreviewProvider {
    static var previews: some View {
        OrdersView()
    }
}

struct OrderRow_Previews: PreviewProvider {
    static var previews: some View {
        OrderRow(
            order: Order(
                id: UUID(),
                userId: UUID(),
                planId: UUID(),
                price: Decimal(100),
                datetime: Date(),
                amount: Decimal(10),
                cost: Decimal(1000)
            ),
            plan: Plan(
                id: UUID(),
                userId: UUID(),
                assetType: "crypto",
                assetName: "Bitcoin",
                cycle: 1,
                cycleUnit: "daily",
                cycleAmount: 100,
                cycleCurrency: "USD",
                positionClosed: false,
                createdAt: Date(),
                updatedAt: Date()
            ),
            onTap: {
                print("Tapped")
            },
            showCardStyle: true
        )
    }
}
