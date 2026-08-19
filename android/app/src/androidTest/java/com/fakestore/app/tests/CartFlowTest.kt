package com.fakestore.app.tests

import androidx.compose.ui.test.junit4.createAndroidComposeRule
import com.fakestore.app.MainActivity
import com.fakestore.app.pageobjects.CartPageObject
import com.fakestore.app.pageobjects.CheckoutPageObject
import com.fakestore.app.pageobjects.HomePageObject
import com.fakestore.app.pageobjects.NavigationPageObject
import com.fakestore.app.pageobjects.ProductDetailPageObject
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import org.junit.Before
import org.junit.Rule
import org.junit.Test

@HiltAndroidTest
class CartFlowTest {

    @get:Rule(order = 0)
    val hiltRule = HiltAndroidRule(this)

    @get:Rule(order = 1)
    val composeRule = createAndroidComposeRule<MainActivity>()

    private lateinit var home: HomePageObject
    private lateinit var nav: NavigationPageObject
    private lateinit var detail: ProductDetailPageObject
    private lateinit var cart: CartPageObject
    private lateinit var checkout: CheckoutPageObject

    @Before
    fun setup() {
        hiltRule.inject()
        home = HomePageObject(composeRule)
        nav = NavigationPageObject(composeRule)
        detail = ProductDetailPageObject(composeRule)
        cart = CartPageObject(composeRule)
        checkout = CheckoutPageObject(composeRule)
    }

    @Test
    fun emptyCart_showsEmptyState() {
        nav.tapCartTab()
        cart.assertEmptyState()
    }

    @Test
    fun addProductToCart_showsInCart() {
        home.waitForProducts()
        home.tapProduct(1)
        detail.tapAddToCart()
        detail.tapBack()
        nav.tapCartTab()
        cart.assertItemListVisible()
        cart.assertItemVisible(1)
    }

    @Test
    fun addProduct_andRemove_showsEmptyState() {
        home.waitForProducts()
        home.tapProduct(1)
        detail.tapAddToCart()
        detail.tapBack()
        nav.tapCartTab()
        cart.deleteItem(1)
        cart.assertEmptyState()
    }

    @Test
    fun fullCheckoutFlow() {
        // Add product to cart
        home.waitForProducts()
        home.tapProduct(1)
        detail.tapAddToCart()
        detail.tapBack()

        // Navigate to cart and checkout
        nav.tapCartTab()
        cart.assertSubtotalVisible()
        cart.tapCheckout()

        // Fill checkout form
        checkout.assertScreenVisible()
        checkout.fillShippingForm(
            street = "123 Test St",
            city = "San Francisco",
            zip = "94105",
            phone = "+14155551234"
        )

        // Place order
        checkout.tapPlaceOrder()
        checkout.waitForSuccess()
        checkout.assertSuccessDialog()
    }
}
