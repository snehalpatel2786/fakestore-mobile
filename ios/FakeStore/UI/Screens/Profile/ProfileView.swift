import SwiftUI

struct ProfileView: View {
    @State private var viewModel: ProfileViewModel
    @State private var showLogin = false
    private let authRepository: AuthRepository
    private let orderRepository: OrderRepository

    init(authRepository: AuthRepository, orderRepository: OrderRepository) {
        self._viewModel = State(initialValue: ProfileViewModel(authRepository: authRepository))
        self.authRepository = authRepository
        self.orderRepository = orderRepository
    }

    var body: some View {
        NavigationStack {
            List {
                if viewModel.isLoggedIn {
                    // User Info Section
                    if let user = viewModel.currentUser {
                        Section {
                            HStack(spacing: AppTheme.Spacing.md) {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundStyle(AppTheme.Colors.primary)

                                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                                    Text(user.fullName)
                                        .font(AppTheme.Fonts.headline)
                                        .accessibilityIdentifier("profile_user_name")

                                    Text(user.email)
                                        .font(AppTheme.Fonts.subheadline)
                                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                                        .accessibilityIdentifier("profile_user_email")
                                }
                            }
                            .padding(.vertical, AppTheme.Spacing.sm)
                        }
                    }

                    // Menu Items
                    Section("Account") {
                        NavigationLink {
                            OrderHistoryView(orderRepository: orderRepository)
                        } label: {
                            Label("Order History", systemImage: "bag")
                        }
                        .accessibilityIdentifier("profile_orders_button")

                        NavigationLink {
                            Text("Favorites are available in the Favorites tab")
                                .font(AppTheme.Fonts.body)
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        } label: {
                            Label("Favorites", systemImage: "heart")
                        }
                        .accessibilityIdentifier("profile_favorites_button")
                    }

                    // App Info
                    Section("App") {
                        HStack {
                            Label("Version", systemImage: "info.circle")
                            Spacer()
                            Text("1.0.0")
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                        }
                        .accessibilityIdentifier("profile_version")
                    }

                    // Logout
                    Section {
                        Button(role: .destructive) {
                            viewModel.logout()
                        } label: {
                            Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                                .foregroundStyle(AppTheme.Colors.destructive)
                        }
                        .accessibilityIdentifier("profile_logout_button")
                    }
                } else {
                    // Not Logged In
                    Section {
                        VStack(spacing: AppTheme.Spacing.lg) {
                            Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.system(size: 60))
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)

                            Text("Sign in to access your account")
                                .font(AppTheme.Fonts.body)
                                .foregroundStyle(AppTheme.Colors.secondaryLabel)
                                .multilineTextAlignment(.center)

                            Button {
                                showLogin = true
                            } label: {
                                Text("Login / Register")
                                    .font(AppTheme.Fonts.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(AppTheme.Spacing.md)
                                    .background(AppTheme.Colors.primary)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
                            }
                            .accessibilityIdentifier("profile_login_button")
                        }
                        .padding(.vertical, AppTheme.Spacing.lg)
                    }
                }
            }
            .navigationTitle("Profile")
            .task {
                await viewModel.restoreSession()
            }
            .sheet(isPresented: $showLogin) {
                LoginView(authRepository: authRepository)
            }
        }
    }
}
