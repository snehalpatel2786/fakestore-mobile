package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput

class CheckoutPageObject(private val rule: ComposeTestRule) {

    fun assertScreenVisible() {
        rule.onNodeWithTag("checkout_title").assertIsDisplayed()
    }

    fun enterStreet(street: String) {
        rule.onNodeWithTag("checkout_address_street").performTextInput(street)
    }

    fun enterCity(city: String) {
        rule.onNodeWithTag("checkout_address_city").performTextInput(city)
    }

    fun enterZip(zip: String) {
        rule.onNodeWithTag("checkout_address_zip").performTextInput(zip)
    }

    fun enterPhone(phone: String) {
        rule.onNodeWithTag("checkout_phone").performTextInput(phone)
    }

    fun togglePaymentMethod() {
        rule.onNodeWithTag("checkout_payment_switch").performClick()
        rule.waitForIdle()
    }

    fun tapPlaceOrder() {
        rule.onNodeWithTag("checkout_place_order_button").performClick()
        rule.waitForIdle()
    }

    fun assertOrderTotal() {
        rule.onNodeWithTag("checkout_total").assertIsDisplayed()
    }

    fun assertSuccessDialog() {
        rule.onNodeWithTag("checkout_success_dialog").assertIsDisplayed()
    }

    fun tapViewOrders() {
        rule.onNodeWithTag("checkout_success_view_orders_button").performClick()
        rule.waitForIdle()
    }

    fun assertLoadingVisible() {
        rule.onNodeWithTag("checkout_loading").assertIsDisplayed()
    }

    fun fillShippingForm(street: String, city: String, zip: String, phone: String) {
        enterStreet(street)
        enterCity(city)
        enterZip(zip)
        enterPhone(phone)
    }

    fun waitForSuccess(timeoutMs: Long = 10000) {
        rule.waitUntil(timeoutMs) {
            rule.onAllNodes(hasTestTag("checkout_success_dialog"))
                .fetchSemanticsNodes().isNotEmpty()
        }
    }
}
