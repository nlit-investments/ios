import SwiftUI

struct PlanPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedPlan: Plan?
    @State private var searchText: String = ""
    
    private var filteredPlans: [Plan] {
        let plans = AppState.shared.cachedPlans.filter { !$0.positionClosed }
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            return plans
        }
        return plans.filter { plan in
            plan.assetName.localizedCaseInsensitiveContains(trimmed) ||
            plan.assetType.localizedCaseInsensitiveContains(trimmed)
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                if filteredPlans.isEmpty {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "tray")
                                .font(.system(size: 48))
                                .foregroundColor(AppTheme.textTertiary)
                            Text("No plans available")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            Text("Create a plan first to add orders")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }
                } else {
                    Section("Available Plans") {
                        ForEach(filteredPlans) { plan in
                            planRow(plan)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $searchText, prompt: "Search plans")
            .navigationTitle("Select Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func planRow(_ plan: Plan) -> some View {
        Button(action: {
            selectedPlan = plan
            dismiss()
        }) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(plan.assetType.uppercased())
                            .font(.caption2.weight(.bold))
                            .foregroundColor(AppTheme.primary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AppTheme.primaryLight)
                            .cornerRadius(4)
                        
                        Text(plan.assetName)
                            .font(.headline.weight(.semibold))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    
                    HStack(spacing: 4) {
                        Text("\(plan.cycle)")
                        Text(LocalizedStringKey(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle)))
                        Text("/ \(plan.cycleAmount) \(plan.cycleCurrency)")
                    }
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                }
                
                Spacer()
                
                if selectedPlan?.id == plan.id {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundColor(AppTheme.primary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct PlanPickerView_Previews: PreviewProvider {
    static var previews: some View {
        PlanPickerView(selectedPlan: .constant(nil))
            .environmentObject(AppState.shared)
    }
}