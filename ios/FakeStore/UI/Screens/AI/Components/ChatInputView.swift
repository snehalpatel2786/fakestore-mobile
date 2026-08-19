import SwiftUI

struct ChatInputView: View {
    @Binding var text: String
    let isProcessing: Bool
    let onSend: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: AppTheme.Spacing.md) {
                TextField("Ask me anything about our products...", text: $text, axis: .vertical)
                    .lineLimit(1...4)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(AppTheme.Colors.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.pill))
                    .accessibilityIdentifier("ai_chat_input")
                    .onSubmit {
                        if canSend { onSend() }
                    }

                Button {
                    onSend()
                } label: {
                    Image(systemName: isProcessing ? "stop.circle.fill" : "paperplane.fill")
                        .font(.title3)
                        .foregroundStyle(canSend ? AppTheme.Colors.primary : AppTheme.Colors.secondaryLabel)
                }
                .disabled(!canSend)
                .accessibilityIdentifier("ai_send_button")
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.background)
        }
    }

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isProcessing
    }
}
