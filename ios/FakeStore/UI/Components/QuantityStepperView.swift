import SwiftUI

struct QuantityStepperView: View {
    let quantity: Int
    let onQuantityChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button {
                if quantity > 1 {
                    onQuantityChange(quantity - 1)
                }
            } label: {
                Image(systemName: "minus")
                    .font(.caption.bold())
                    .frame(width: 28, height: 28)
                    .foregroundStyle(quantity > 1 ? AppTheme.Colors.primary : AppTheme.Colors.secondaryLabel)
            }
            .accessibilityIdentifier("quantity_minus_button")
            .disabled(quantity <= 1)

            Text("\(quantity)")
                .font(AppTheme.Fonts.body)
                .frame(minWidth: 30)
                .accessibilityIdentifier("quantity_value")

            Button {
                onQuantityChange(quantity + 1)
            } label: {
                Image(systemName: "plus")
                    .font(.caption.bold())
                    .frame(width: 28, height: 28)
                    .foregroundStyle(AppTheme.Colors.primary)
            }
            .accessibilityIdentifier("quantity_plus_button")
        }
        .background(AppTheme.Colors.tertiaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))
        .accessibilityIdentifier("quantity_stepper")
    }
}
