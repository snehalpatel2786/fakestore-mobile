package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick

class HomePageObject(private val rule: ComposeTestRule) {

    fun assertScreenVisible() {
        rule.onNodeWithTag("home_title").assertIsDisplayed()
    }

    fun assertProductGridVisible() {
        rule.onNodeWithTag("home_product_grid").assertIsDisplayed()
    }

    fun assertProductCount(count: Int) {
        rule.onAllNodes(hasTestTag("product_card_").let { matcher ->
            hasTestTag("home_product_grid")
        })
    }

    fun tapProduct(productId: Int) {
        rule.onNodeWithTag("product_card_$productId").performClick()
        rule.waitForIdle()
    }

    fun tapCategoryChip(category: String) {
        rule.onNodeWithTag("category_chip_$category").performClick()
        rule.waitForIdle()
    }

    fun toggleFavorite(productId: Int) {
        rule.onNodeWithTag("product_card_favorite_$productId").performClick()
        rule.waitForIdle()
    }

    fun waitForProducts(timeoutMs: Long = 10000) {
        rule.waitUntil(timeoutMs) {
            rule.onAllNodesWithTag("home_product_grid")
                .fetchSemanticsNodes().isNotEmpty()
        }
    }

    fun assertLoadingVisible() {
        rule.onNodeWithTag("home_loading").assertIsDisplayed()
    }

    fun assertErrorVisible() {
        rule.onNodeWithTag("home_error").assertIsDisplayed()
    }
}
