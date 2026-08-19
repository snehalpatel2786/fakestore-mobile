package com.fakestore.app.tests

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import com.fakestore.app.MainActivity
import com.fakestore.app.pageobjects.HomePageObject
import com.fakestore.app.pageobjects.NavigationPageObject
import com.fakestore.app.pageobjects.ProductDetailPageObject
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import org.junit.Before
import org.junit.Rule
import org.junit.Test

@HiltAndroidTest
class HomeScreenTest {

    @get:Rule(order = 0)
    val hiltRule = HiltAndroidRule(this)

    @get:Rule(order = 1)
    val composeRule = createAndroidComposeRule<MainActivity>()

    private lateinit var home: HomePageObject
    private lateinit var nav: NavigationPageObject
    private lateinit var detail: ProductDetailPageObject

    @Before
    fun setup() {
        hiltRule.inject()
        home = HomePageObject(composeRule)
        nav = NavigationPageObject(composeRule)
        detail = ProductDetailPageObject(composeRule)
    }

    @Test
    fun homeScreen_displaysOnLaunch() {
        home.assertScreenVisible()
    }

    @Test
    fun homeScreen_loadsProducts() {
        home.waitForProducts()
        home.assertProductGridVisible()
    }

    @Test
    fun tapProduct_navigatesToDetail() {
        home.waitForProducts()
        home.tapProduct(1)
        detail.assertScreenVisible()
    }

    @Test
    fun tapProduct_andBack_returnsToHome() {
        home.waitForProducts()
        home.tapProduct(1)
        detail.tapBack()
        home.assertScreenVisible()
    }

    @Test
    fun tapFavorite_togglesFavoriteState() {
        home.waitForProducts()
        home.toggleFavorite(1)
        // Navigate to favorites to verify
        nav.tapFavoritesTab()
        composeRule.onNodeWithTag("product_card_1").assertIsDisplayed()
    }
}
