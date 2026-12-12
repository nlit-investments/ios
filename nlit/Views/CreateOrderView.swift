import SwiftUI

struct CreateOrderView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: CreateOrderViewModel

    init(planId: UUID? = nil, editingOrder: Order? = nil) {
        _viewModel = StateObject(wrappedValue: CreateOrderViewModel(planId: planId, editingOrder: editingOrder))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Order Details") {
                    Button(action: {
                        viewModel.showPlanPicker = true
                    }) {
                        HStack {
                            Text("Plan")
                            Spacer()
                            Text(viewModel.selectedPlan?.assetName ?? "Select a plan")
                                .foregroundStyle(viewModel.selectedPlan == nil ? .secondary : .primary)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.planId != nil)
                    
                    HStack {
                        Text("Price")
                        if ((viewModel.selectedPlan?.cycleCurrency) != nil) {
                            Text("(\(viewModel.selectedPlan?.cycleCurrency ?? ""))")
                        }
                        Spacer()
                        TextField("Price", text: decimalBinding($viewModel.priceText, maxFractionDigits: 2))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Quantity")
                        Spacer()
                        TextField("Amount", text: decimalBinding($viewModel.amountText, maxFractionDigits: 8))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Cost")
                        Spacer()
                        TextField("Cost", text: decimalBinding($viewModel.costText, maxFractionDigits: 2))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    DatePicker("Date & Time", selection: $viewModel.datetime, displayedComponents: [.date, .hourAndMinute])
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(AppTheme.error)
                    }
                }
            }
            .navigationTitle(viewModel.isEditing ? "Edit Order" : "New Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                    } else {
                        Button("Save") {
                            if viewModel.isEditing {
                                Task {
                                    await viewModel.updateOrder()
                                }
                            } else {
                                Task {
                                    await viewModel.createOrder()
                                }
                            }
                        }
                        .disabled(!viewModel.canSubmit || viewModel.isLoading)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showPlanPicker) {
                PlanPickerView(selectedPlan: $viewModel.selectedPlan)
            }
            .sheet(isPresented: $viewModel.showReauthentication) {
                ReauthenticationView {
                    viewModel.showReauthentication = false
                    Task {
                        if viewModel.isEditing {
                            await viewModel.updateOrder()
                        } else {
                            await viewModel.createOrder()
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .createOrderSuccess)) { _ in
                dismiss()
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
    }

    private func decimalBinding(_ binding: Binding<String>, maxFractionDigits: Int) -> Binding<String> {
        Binding(
            get: { binding.wrappedValue },
            set: {
                binding.wrappedValue = Self.sanitizeDecimalInput($0, maxFractionDigits: maxFractionDigits)
            }
        )
    }

    private static func sanitizeDecimalInput(_ value: String, maxFractionDigits: Int) -> String {
        var result = ""
        var hasDecimalPoint = false
        var fractionDigits = 0

        for character in value {
            if character.isWholeNumber {
                if hasDecimalPoint {
                    guard fractionDigits < maxFractionDigits else { continue }
                    fractionDigits += 1
                }
                result.append(character)
            } else if character == "." || character == "," {
                guard !hasDecimalPoint else { continue }
                hasDecimalPoint = true
                result.append(".")
            }
        }

        if result.hasPrefix(".") {
            result.insert("0", at: result.startIndex)
        }

        return result
    }
}
