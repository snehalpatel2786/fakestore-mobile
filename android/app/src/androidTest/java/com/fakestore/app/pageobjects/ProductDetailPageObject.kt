package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick

class ProductDetailPageObject(private val rule: ComposeTestRule) {

    fun assertScreenVisible() {
        rule.onNodeWithTag("detail_title").assertIsDisplayed()
    }

    fun assertProductTitle(title: String) {
        rule.onNodeWithTag("detail_title").assertTextContains(title)
    }

    fun assertPriceVisible() {
        rule.onNodeWithTag("detail_price").assertIsDisplayed()
    }

    fun assertImageVisible() {
        rule.onNodeWithTag("detail_image").assertIsDisplayed()
    }

    fun tapAddToCart() {
        rule.onNodeWithTag("detail_add_to_cart_button").performClick()
        rule.waitForIdle()
    }

    fun tapFavorite() {
        rule.onNodeWithTag("detail_favorite_button").performClick()
        rule.waitForIdle()
    }

    fun increaseQuantity() {
        rule.onNodeWithTag("quantity_plus").performClick()
        rule.waitForIdle()
    }

    fun decreaseQuantity() {
        rule.onNodeWithTag("quantity_minus").performClick()
        rule.waitForIdle()
    }

    fun assertQuantity(value: String) {
        rule.onNodeWithTag("quantity_value").assertTextContains(value)
    }

    fun tapBack() {
        rule.onNodeWithTag("detail_back_button").performClick()
        rule.waitForIdle()
    }
}
