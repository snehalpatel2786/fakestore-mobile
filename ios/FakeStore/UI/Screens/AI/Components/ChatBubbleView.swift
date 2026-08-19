import SwiftUI

struct ChatBubbleView: View {
    let message: ChatMessage
    let onAddToCart: (Product) -> Void

    var body: some View {
        HStack(alignment: .top) {
            if message.role == .user { Spacer(minLength: 60) }

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: AppTheme.Spacing.sm) {
                if message.role == .assistant {
                    HStack(spacing: AppTheme.Spacing.xs) {
                        Image(systemName: "sparkles")
                            .font(.caption)
                            .foregroundStyle(AppTheme.Colors.primary)
                        Text("AI Assistant")
                            .font(.caption2.bold())
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    }
                }

                if !message.toolCalls.isEmpty {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        ForEach(message.toolCalls) { call in
                            ToolStatusView(toolCall: call)
                        }
                    }
                }

                if !message.content.isEmpty {
                    Text(message.content)
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(message.role == .user ? .white : AppTheme.Colors.label)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(
                            message.role == .user
                                ? AppTheme.Colors.primary
                                : AppTheme.Colors.secondaryBackground
                        )
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large))
                        .accessibilityIdentifier(
                            message.role == .user ? "chat_user_bubble" : "chat_assistant_bubble"
                        )
                }

                if message.isStreaming && message.content.isEmpty {
                    TypingIndicator()
                }

                let uniqueProducts = message.productCards.uniqued()
                if !uniqueProducts.isEmpty {
                    AIProductCarouselView(products: uniqueProducts) { product in
                        onAddToCart(product)
                    }
                }

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.Colors.secondaryLabel)
            }

            if message.role == .assistant { Spacer(minLength: 60) }
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.vertical, AppTheme.Spacing.xs)
    }
}

private struct TypingIndicator: View {
    @State private var phase = 0.0

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(AppTheme.Colors.secondaryLabel)
                    .frame(width: 7, height: 7)
                    .opacity(dotOpacity(for: index))
            }
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.vertical, AppTheme.Spacing.md)
        .background(AppTheme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                phase = 1.0
            }
        }
        .accessibilityIdentifier("typing_indicator")
    }

    private func dotOpacity(for index: Int) -> Double {
        let offset = Double(index) * 0.3
        return 0.3 + 0.7 * max(0, sin(.pi * (phase - offset)))
    }
}

private extension Array where Element == Product {
    func uniqued() -> [Product] {
        var seen = Set<Int>()
        return filter { seen.insert($0.id).inserted }
    }
}
