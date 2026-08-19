import SwiftUI

struct RegisterView: View {
    @Bindable var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showSuccessAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xl) {
                VStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 50))
                        .foregroundStyle(AppTheme.Colors.primary)

                    Text("Create Account")
                        .font(AppTheme.Fonts.title)
                }
                .padding(.top, AppTheme.Spacing.xl)

                VStack(spacing: AppTheme.Spacing.md) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        TextField("First Name", text: $viewModel.registerFirstName)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.givenName)
                            .accessibilityIdentifier("register_firstname_field")

                        TextField("Last Name", text: $viewModel.registerLastName)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.familyName)
                            .accessibilityIdentifier("register_lastname_field")
                    }

                    TextField("Email", text: $viewModel.registerEmail)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("register_email_field")

                    TextField("Username", text: $viewModel.registerUsername)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.username)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("register_username_field")

                    SecureField("Password", text: $viewModel.registerPassword)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.newPassword)
                        .accessibilityIdentifier("register_password_field")

                    TextField("Phone", text: $viewModel.registerPhone)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                        .accessibilityIdentifier("register_phone_field")
                }
                .padding(.horizontal, AppTheme.Spacing.lg)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(AppTheme.Fonts.subheadline)
                        .foregroundStyle(AppTheme.Colors.destructive)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .accessibilityIdentifier("register_error_message")
                }

                Button {
                    Task {
                        let success = await viewModel.register()
                        if success {
                            showSuccessAlert = true
                        }
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Create Account")
                                .font(AppTheme.Fonts.headline)
                        }
                        Spacer()
                    }
                    .padding(AppTheme.Spacing.md)
                    .background(viewModel.isRegisterFormValid ? AppTheme.Colors.primary : AppTheme.Colors.secondaryLabel)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                }
                .disabled(!viewModel.isRegisterFormValid || viewModel.isLoading)
                .padding(.horizontal, AppTheme.Spacing.lg)
                .accessibilityIdentifier("register_button")
            }
        }
        .navigationTitle("Register")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Account Created", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
            .accessibilityIdentifier("register_success_ok")
        } message: {
            Text("Your account has been created. Please log in.")
        }
    }
}
