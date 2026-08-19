package com.fakestore.app.ui.navigation

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Face
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.ShoppingCart
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.ui.screens.ai.AskAIScreen
import com.fakestore.app.ui.screens.auth.LoginScreen
import com.fakestore.app.ui.screens.auth.RegisterScreen
import com.fakestore.app.ui.screens.cart.CartScreen
import com.fakestore.app.ui.screens.checkout.CheckoutScreen
import com.fakestore.app.ui.screens.favorites.FavoritesScreen
import com.fakestore.app.ui.screens.home.HomeScreen
import com.fakestore.app.ui.screens.orders.OrderHistoryScreen
import com.fakestore.app.ui.screens.productdetail.ProductDetailScreen
import com.fakestore.app.ui.screens.profile.ProfileScreen
import com.fakestore.app.ui.screens.search.SearchScreen
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.map
import javax.inject.Inject

sealed class Screen(val route: String, val title: String) {
    data object Home : Screen("home", "Home")
    data object Search : Screen("search", "Search")
    data object Favorites : Screen("favorites", "Favorites")
    data object Cart : Screen("cart", "Cart")
    data object Profile : Screen("profile", "Profile")
    data object Login : Screen("login", "Login")
    data object Register : Screen("register", "Register")
    data object OrderHistory : Screen("order_history", "Order History")
    data object AskAI : Screen("ask_ai", "Ask AI")
    data object Checkout : Screen("checkout", "Checkout")
    data object ProductDetail : Screen("product_detail/{productId}", "Product Detail") {
        fun createRoute(productId: Int) = "product_detail/$productId"
    }
}

data class BottomNavItem(
    val screen: Screen,
    val icon: ImageVector,
    val label: String,
    val testTag: String
)

@HiltViewModel
class NavViewModel @Inject constructor(
    cartRepository: ICartRepository
) : ViewModel() {
    val cartItemCount = cartRepository.getCartItemCount()
}

private val bottomNavItems = listOf(
    BottomNavItem(Screen.Home, Icons.Default.Home, "Home", "nav_home"),
    BottomNavItem(Screen.Search, Icons.Default.Search, "Search", "nav_search"),
    BottomNavItem(Screen.AskAI, Icons.Default.Face, "Ask AI", "ask_ai_tab"),
    BottomNavItem(Screen.Favorites, Icons.Default.Favorite, "Favorites", "nav_favorites"),
    BottomNavItem(Screen.Cart, Icons.Default.ShoppingCart, "Cart", "nav_cart"),
    BottomNavItem(Screen.Profile, Icons.Default.Person, "Profile", "nav_profile")
)

private val bottomNavRoutes = bottomNavItems.map { it.screen.route }.toSet()

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppNavigation() {
    val navController = rememberNavController()
    val navBackStackEntry by navController.currentBackStackEntryAsState()
    val currentDestination = navBackStackEntry?.destination
    val currentRoute = currentDestination?.route

    val navViewModel: NavViewModel = hiltViewModel()
    val cartCount by navViewModel.cartItemCount.collectAsState(initial = 0)

    val showBottomBar = currentRoute in bottomNavRoutes

    val currentScreenTitle = when (currentRoute) {
        Screen.Home.route -> Screen.Home.title
        Screen.Search.route -> Screen.Search.title
        Screen.Favorites.route -> Screen.Favorites.title
        Screen.AskAI.route -> Screen.AskAI.title
        Screen.Cart.route -> Screen.Cart.title
        Screen.Profile.route -> Screen.Profile.title
        Screen.Login.route -> Screen.Login.title
        Screen.Register.route -> Screen.Register.title
        Screen.OrderHistory.route -> Screen.OrderHistory.title
        Screen.Checkout.route -> Screen.Checkout.title
        Screen.ProductDetail.route -> Screen.ProductDetail.title
        else -> "FakeStore"
    }

    val showBackButton = currentRoute !in bottomNavRoutes

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = currentScreenTitle,
                        modifier = Modifier.testTag("top_bar_title")
                    )
                },
                navigationIcon = {
                    if (showBackButton) {
                        IconButton(
                            onClick = { navController.popBackStack() },
                            modifier = Modifier
                                .testTag("back_button")
                                .semantics { contentDescription = "Navigate back" }
                        ) {
                            Icon(
                                imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                                contentDescription = null
                            )
                        }
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primary,
                    titleContentColor = MaterialTheme.colorScheme.onPrimary,
                    navigationIconContentColor = MaterialTheme.colorScheme.onPrimary
                ),
                modifier = Modifier.testTag("top_app_bar")
            )
        },
        bottomBar = {
            if (showBottomBar) {
                NavigationBar(
                    modifier = Modifier.testTag("bottom_navigation_bar")
                ) {
                    bottomNavItems.forEach { item ->
                        val selected = currentDestination?.hierarchy?.any {
                            it.route == item.screen.route
                        } == true

                        NavigationBarItem(
                            selected = selected,
                            onClick = {
                                navController.navigate(item.screen.route) {
                                    popUpTo(navController.graph.findStartDestination().id) {
                                        saveState = true
                                    }
                                    launchSingleTop = true
                                    restoreState = true
                                }
                            },
                            icon = {
                                if (item.screen == Screen.Cart && cartCount > 0) {
                                    BadgedBox(
                                        badge = {
                                            Badge(
                                                modifier = Modifier
                                                    .testTag("cart_badge")
                                                    .semantics {
                                                        contentDescription = "$cartCount items in cart"
                                                    }
                                            ) {
                                                Text(text = cartCount.toString())
                                            }
                                        }
                                    ) {
                                        Icon(
                                            imageVector = item.icon,
                                            contentDescription = null
                                        )
                                    }
                                } else {
                                    Icon(
                                        imageVector = item.icon,
                                        contentDescription = null
                                    )
                                }
                            },
                            label = { Text(text = item.label) },
                            modifier = Modifier
                                .testTag(item.testTag)
                                .semantics { contentDescription = "Navigate to ${item.label}" }
                        )
                    }
                }
            }
        }
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = Screen.Home.route,
            modifier = Modifier.padding(innerPadding)
        ) {
            composable(Screen.Home.route) {
                HomeScreen(
                    onProductClick = { productId ->
                        navController.navigate(Screen.ProductDetail.createRoute(productId))
                    },
                    onCartClick = {
                        navController.navigate(Screen.Cart.route)
                    }
                )
            }
            composable(Screen.Search.route) {
                SearchScreen(
                    onProductClick = { productId ->
                        navController.navigate(Screen.ProductDetail.createRoute(productId))
                    }
                )
            }
            composable(Screen.AskAI.route) {
                AskAIScreen(
                    onProductClick = { productId ->
                        navController.navigate(Screen.ProductDetail.createRoute(productId))
                    }
                )
            }
            composable(Screen.Favorites.route) {
                FavoritesScreen(
                    onProductClick = { productId ->
                        navController.navigate(Screen.ProductDetail.createRoute(productId))
                    }
                )
            }
            composable(Screen.Cart.route) {
                CartScreen(
                    onCheckoutClick = {
                        navController.navigate(Screen.Checkout.route)
                    },
                    onContinueShopping = {
                        navController.navigate(Screen.Home.route) {
                            popUpTo(navController.graph.findStartDestination().id) {
                                saveState = true
                            }
                            launchSingleTop = true
                            restoreState = true
                        }
                    }
                )
            }
            composable(Screen.Profile.route) {
                ProfileScreen(
                    onLoginClick = {
                        navController.navigate(Screen.Login.route)
                    },
                    onOrdersClick = {
                        navController.navigate(Screen.OrderHistory.route)
                    },
                    onFavoritesClick = {
                        navController.navigate(Screen.Favorites.route)
                    }
                )
            }
            composable(Screen.Login.route) {
                LoginScreen(
                    onLoginSuccess = {
                        navController.navigate(Screen.Home.route) {
                            popUpTo(Screen.Login.route) { inclusive = true }
                        }
                    },
                    onRegisterClick = {
                        navController.navigate(Screen.Register.route)
                    }
                )
            }
            composable(Screen.Register.route) {
                RegisterScreen(
                    onRegisterSuccess = {
                        navController.navigate(Screen.Home.route) {
                            popUpTo(Screen.Register.route) { inclusive = true }
                        }
                    },
                    onBackClick = {
                        navController.popBackStack()
                    }
                )
            }
            composable(
                route = Screen.ProductDetail.route,
                arguments = listOf(
                    navArgument("productId") { type = NavType.IntType }
                )
            ) { backStackEntry ->
                val productId = backStackEntry.arguments?.getInt("productId") ?: 0
                ProductDetailScreen(
                    productId = productId,
                    onBackClick = {
                        navController.popBackStack()
                    },
                    onCartClick = {
                        navController.navigate(Screen.Cart.route)
                    }
                )
            }
            composable(Screen.Checkout.route) {
                CheckoutScreen(
                    onOrderPlaced = {
                        navController.navigate(Screen.OrderHistory.route) {
                            popUpTo(Screen.Cart.route) { inclusive = true }
                        }
                    },
                    onBackClick = {
                        navController.popBackStack()
                    }
                )
            }
            composable(Screen.OrderHistory.route) {
                OrderHistoryScreen(
                    onBackClick = {
                        navController.popBackStack()
                    }
                )
            }
        }
    }
}
