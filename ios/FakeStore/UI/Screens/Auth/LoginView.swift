import SwiftUI

struct LoginView: View {
    @State private var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    var onLoginSuccess: (() -> Void)?

    init(authRepository: AuthRepository, onLoginSuccess: (() -> Void)? = nil) {
        self._viewModel = State(initialValue: AuthViewModel(authRepository: authRepository))
        self.onLoginSuccess = onLoginSuccess
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Logo
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(AppTheme.Colors.primary)

                        Text("FakeStore")
                            .font(AppTheme.Fonts.largeTitle)

                        Text("Sign in to continue")
                            .font(AppTheme.Fonts.subheadline)
                            .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    }
                    .padding(.top, AppTheme.Spacing.xxxl)

                    // Form
                    VStack(spacing: AppTheme.Spacing.md) {
                        TextField("Username", text: $viewModel.loginUsername)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.username)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .accessibilityIdentifier("login_username_field")

                        SecureField("Password", text: $viewModel.loginPassword)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.password)
                            .accessibilityIdentifier("login_password_field")
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)

                    // Error Message
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(AppTheme.Fonts.subheadline)
                            .foregroundStyle(AppTheme.Colors.destructive)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, AppTheme.Spacing.lg)
                            .accessibilityIdentifier("login_error_message")
                    }

                    // Login Button
                    Button {
                        Task {
                            let success = await viewModel.login()
                            if success {
                                onLoginSuccess?()
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Login")
                                    .font(AppTheme.Fonts.headline)
                            }
                            Spacer()
                        }
                        .padding(AppTheme.Spacing.md)
                        .background(viewModel.isLoginFormValid ? AppTheme.Colors.primary : AppTheme.Colors.secondaryLabel)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                    }
                    .disabled(!viewModel.isLoginFormValid || viewModel.isLoading)
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .accessibilityIdentifier("login_button")

                    // Demo Credentials
                    Button {
                        viewModel.fillDemoCredentials()
                    } label: {
                        Text("Use Demo Credentials")
                            .font(AppTheme.Fonts.subheadline)
                            .foregroundStyle(AppTheme.Colors.secondary)
                    }
                    .accessibilityIdentifier("login_demo_button")

                    // Register Link
                    NavigationLink {
                        RegisterView(viewModel: viewModel)
                    } label: {
                        HStack {
                            Text("Don't have an account?")
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                            Text("Register")
                                .foregroundStyle(AppTheme.Colors.primary)
                                .fontWeight(.semibold)
                        }
                        .font(AppTheme.Fonts.subheadline)
                    }
                    .accessibilityIdentifier("login_register_link")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
