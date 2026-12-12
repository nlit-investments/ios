import SwiftUI

struct PlansView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.spacingLarge) {
                Text("Plans")
                    .font(.title.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text("Manage your subscription plans")
                    .font(.body)
                    .foregroundColor(AppTheme.textSecondary)
                
                // Add plans content here
            }
            .padding(AppTheme.padding)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }
}

struct PlansView_Previews: PreviewProvider {
    static var previews: some View {
        PlansView()
    }
}
