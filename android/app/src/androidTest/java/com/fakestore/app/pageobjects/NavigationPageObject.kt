package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick

class NavigationPageObject(private val rule: ComposeTestRule) {

    fun tapHomeTab() {
        rule.onNodeWithTag("nav_home").performClick()
        rule.waitForIdle()
    }

    fun tapSearchTab() {
        rule.onNodeWithTag("nav_search").performClick()
        rule.waitForIdle()
    }

    fun tapFavoritesTab() {
        rule.onNodeWithTag("nav_favorites").performClick()
        rule.waitForIdle()
    }

    fun tapCartTab() {
        rule.onNodeWithTag("nav_cart").performClick()
        rule.waitForIdle()
    }

    fun tapProfileTab() {
        rule.onNodeWithTag("nav_profile").performClick()
        rule.waitForIdle()
    }

    fun assertBottomBarVisible() {
        rule.onNodeWithTag("bottom_navigation_bar").assertIsDisplayed()
    }

    fun assertCartBadgeVisible() {
        rule.onNodeWithTag("cart_badge").assertIsDisplayed()
    }

    fun tapBackButton() {
        rule.onNodeWithTag("back_button").performClick()
        rule.waitForIdle()
    }

    fun waitForNode(testTag: String, timeoutMs: Long = 5000) {
        rule.waitUntil(timeoutMs) {
            rule.onAllNodes(hasTestTag(testTag)).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
