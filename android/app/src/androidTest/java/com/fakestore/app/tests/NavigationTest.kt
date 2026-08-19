package com.fakestore.app.tests

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import com.fakestore.app.MainActivity
import com.fakestore.app.pageobjects.NavigationPageObject
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import org.junit.Before
import org.junit.Rule
import org.junit.Test

@HiltAndroidTest
class NavigationTest {

    @get:Rule(order = 0)
    val hiltRule = HiltAndroidRule(this)

    @get:Rule(order = 1)
    val composeRule = createAndroidComposeRule<MainActivity>()

    private lateinit var nav: NavigationPageObject

    @Before
    fun setup() {
        hiltRule.inject()
        nav = NavigationPageObject(composeRule)
    }

    @Test
    fun bottomBar_isVisibleOnLaunch() {
        nav.assertBottomBarVisible()
    }

    @Test
    fun tapSearchTab_showsSearchScreen() {
        nav.tapSearchTab()
        composeRule.onNodeWithTag("search_field").assertIsDisplayed()
    }

    @Test
    fun tapCartTab_showsCartScreen() {
        nav.tapCartTab()
        composeRule.onNodeWithTag("cart_title").assertIsDisplayed()
    }

    @Test
    fun tapProfileTab_showsProfileScreen() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").assertIsDisplayed()
    }

    @Test
    fun tapFavoritesTab_showsFavoritesScreen() {
        nav.tapFavoritesTab()
        composeRule.onNodeWithTag("favorites_empty_state").assertIsDisplayed()
    }

    @Test
    fun tapHomeTab_returnsToHomeScreen() {
        nav.tapCartTab()
        nav.tapHomeTab()
        composeRule.onNodeWithTag("home_title").assertIsDisplayed()
    }
}
