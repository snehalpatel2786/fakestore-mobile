import SwiftUI

struct ToolStatusView: View {
    let toolCall: ToolCall

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Group {
                switch toolCall.status {
                case .pending, .running:
                    ProgressView()
                        .controlSize(.mini)
                case .completed:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.Colors.success)
                        .font(.caption)
                case .failed:
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.Colors.destructive)
                        .font(.caption)
                }
            }
            .frame(width: 14, height: 14)

            Image(systemName: toolCall.icon)
                .font(.caption2)
                .foregroundStyle(AppTheme.Colors.secondaryLabel)

            Text(toolCall.displayName)
                .font(AppTheme.Fonts.caption)
                .foregroundStyle(AppTheme.Colors.secondaryLabel)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(AppTheme.Colors.tertiaryBackground)
        .clipShape(Capsule())
    }
}
