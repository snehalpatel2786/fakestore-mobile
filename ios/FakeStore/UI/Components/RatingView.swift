import SwiftUI

struct RatingView: View {
    let rating: Double
    let count: Int
    var showCount: Bool = true

    var body: some View {
        HStack(spacing: AppTheme.Spacing.xxs) {
            HStack(spacing: 1) {
                ForEach(1...5, id: \.self) { index in
                    Image(systemName: starImageName(for: index))
                        .font(.caption2)
                        .foregroundStyle(AppTheme.Colors.starFilled)
                }
            }

            if showCount {
                Text("(\(count))")
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryLabel)
            }
        }
        .accessibilityIdentifier("rating_view")
    }

    private func starImageName(for index: Int) -> String {
        let threshold = Double(index)
        if rating >= threshold {
            return "star.fill"
        } else if rating >= threshold - 0.5 {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }
}
