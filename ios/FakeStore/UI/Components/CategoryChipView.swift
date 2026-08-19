import SwiftUI

struct CategoryChipView: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(name.capitalized)
                .font(AppTheme.Fonts.subheadline)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.secondaryBackground)
                .foregroundStyle(isSelected ? .white : AppTheme.Colors.label)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : AppTheme.Colors.secondaryLabel.opacity(0.3), lineWidth: 1)
                )
        }
        .accessibilityIdentifier("category_chip_\(name)")
    }
}
