import SwiftUI

struct AskAIView: View {
    @Environment(CartRepository.self) private var cartRepository

    let productRepository: ProductRepository
    let favoriteRepository: FavoriteRepository

    @State private var viewModel: AskAIViewModel?
    @State private var aiRepository: AIRepository?
    @State private var showApiKeySheet = false
    @State private var apiKeyInput = ""

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    chatContent(vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Ask AI")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        if let vm = viewModel, !vm.messages.isEmpty {
                            Button {
                                vm.clearChat()
                            } label: {
                                Image(systemName: "trash")
                                    .font(.body)
                            }
                            .accessibilityIdentifier("ai_clear_chat")
                        }

                        Button {
                            showApiKeySheet = true
                        } label: {
                            Image(systemName: "gearshape")
                                .font(.body)
                        }
                        .accessibilityIdentifier("ai_settings_button")
                    }
                }
            }
            .sheet(isPresented: $showApiKeySheet) {
                apiKeySheet
            }
            .onAppear {
                if aiRepository == nil {
                    let repo = AIRepository(
                        productRepository: productRepository,
                        cartRepository: cartRepository,
                        favoriteRepository: favoriteRepository
                    )
                    aiRepository = repo
                    viewModel = AskAIViewModel(aiRepository: repo)

                    if !repo.hasApiKey() {
                        showApiKeySheet = true
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func chatContent(_ vm: AskAIViewModel) -> some View {
        @Bindable var bindableVM = vm
        return VStack(spacing: 0) {
            if vm.messages.isEmpty {
                emptyState(vm)
            } else {
                messageList(vm)
            }

            if let error = vm.errorMessage {
                errorBanner(error)
            }

            ChatInputView(
                text: $bindableVM.inputText,
                isProcessing: vm.isProcessing
            ) {
                Task { await vm.sendMessage() }
            }
        }
    }

    private func emptyState(_ vm: AskAIViewModel) -> some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xxl) {
                Spacer(minLength: 40)

                Image(systemName: "sparkles")
                    .font(.system(size: 50))
                    .foregroundStyle(AppTheme.Colors.primary)

                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("Ask AI Shopping Assistant")
                        .font(AppTheme.Fonts.title)
                        .foregroundStyle(AppTheme.Colors.label)

                    Text("I can help you find products, compare items, and manage your cart")
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xxl)
                }

                VStack(spacing: AppTheme.Spacing.md) {
                    Text("Try asking")
                        .font(AppTheme.Fonts.caption)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        .textCase(.uppercase)

                    let suggestions = [
                        "What's the best laptop under $500?",
                        "Compare men's jackets",
                        "Find me gold jewelry",
                        "What's trending in electronics?"
                    ]

                    ForEach(suggestions, id: \.self) { suggestion in
                        Button {
                            vm.inputText = suggestion
                            Task { await vm.sendMessage() }
                        } label: {
                            HStack {
                                Text(suggestion)
                                    .font(AppTheme.Fonts.body)
                                    .foregroundStyle(AppTheme.Colors.label)
                                Spacer()
                                Image(systemName: "arrow.up.circle.fill")
                                    .foregroundStyle(AppTheme.Colors.primary)
                            }
                            .padding(AppTheme.Spacing.lg)
                            .background(AppTheme.Colors.secondaryBackground)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                        }
                        .accessibilityIdentifier("ai_suggestion_\(suggestions.firstIndex(of: suggestion) ?? 0)")
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)

                Spacer(minLength: 20)
            }
        }
        .accessibilityIdentifier("ai_empty_state")
    }

    private func messageList(_ vm: AskAIViewModel) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(vm.messages) { message in
                        ChatBubbleView(message: message) { product in
                            cartRepository.addItem(product, quantity: 1)
                        }
                        .id(message.id)
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .onChange(of: vm.messages.count) { _, _ in
                if let lastId = vm.messages.last?.id {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
            .onChange(of: vm.messages.last?.content) { _, _ in
                if let lastId = vm.messages.last?.id {
                    proxy.scrollTo(lastId, anchor: .bottom)
                }
            }
        }
        .accessibilityIdentifier("ai_message_list")
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppTheme.Colors.warning)
            Text(message)
                .font(AppTheme.Fonts.caption)
                .foregroundStyle(AppTheme.Colors.label)
                .lineLimit(2)
            Spacer()
        }
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.warning.opacity(0.1))
        .accessibilityIdentifier("ai_error_banner")
    }

    private var apiKeySheet: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("sk-ant-...", text: $apiKeyInput)
                        .textContentType(.password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("ai_api_key_field")
                } header: {
                    Text("Claude API Key")
                } footer: {
                    Text("Your API key is stored securely in the device Keychain. Get one at console.anthropic.com")
                }
            }
            .navigationTitle("AI Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        apiKeyInput = ""
                        showApiKeySheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let key = apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !key.isEmpty {
                            viewModel?.setApiKey(key)
                        }
                        apiKeyInput = ""
                        showApiKeySheet = false
                    }
                    .disabled(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("ai_save_key_button")
                }
            }
        }
        .presentationDetents([.medium])
    }
}
