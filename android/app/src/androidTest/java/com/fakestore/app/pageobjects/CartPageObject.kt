package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick

class CartPageObject(private val rule: ComposeTestRule) {

    fun assertScreenVisible() {
        rule.onNodeWithTag("cart_title").assertIsDisplayed()
    }

    fun assertEmptyState() {
        rule.onNodeWithTag("cart_empty_state").assertIsDisplayed()
    }

    fun assertItemListVisible() {
        rule.onNodeWithTag("cart_item_list").assertIsDisplayed()
    }

    fun assertItemVisible(productId: Int) {
        rule.onNodeWithTag("cart_item_$productId").assertIsDisplayed()
    }

    fun deleteItem(productId: Int) {
        rule.onNodeWithTag("cart_item_delete_$productId").performClick()
        rule.waitForIdle()
    }

    fun assertSubtotalVisible() {
        rule.onNodeWithTag("cart_subtotal").assertIsDisplayed()
    }

    fun tapCheckout() {
        rule.onNodeWithTag("cart_checkout_button").performClick()
        rule.waitForIdle()
    }

    fun tapContinueShopping() {
        rule.onNodeWithTag("cart_continue_shopping_button").performClick()
        rule.waitForIdle()
    }

    fun getItemCount(): Int {
        return rule.onAllNodes(hasTestTag("cart_item_list"))
            .fetchSemanticsNodes().size
    }
}
