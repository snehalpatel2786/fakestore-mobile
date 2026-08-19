package com.fakestore.app.pageobjects

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput

class LoginPageObject(private val rule: ComposeTestRule) {

    fun assertScreenVisible() {
        rule.onNodeWithTag("login_title").assertIsDisplayed()
    }

    fun enterUsername(username: String) {
        rule.onNodeWithTag("login_username_field").performTextInput(username)
    }

    fun enterPassword(password: String) {
        rule.onNodeWithTag("login_password_field").performTextInput(password)
    }

    fun tapLogin() {
        rule.onNodeWithTag("login_button").performClick()
        rule.waitForIdle()
    }

    fun tapUseDemoCredentials() {
        rule.onNodeWithTag("login_demo_button").performClick()
        rule.waitForIdle()
    }

    fun tapRegisterLink() {
        rule.onNodeWithTag("login_register_link").performClick()
        rule.waitForIdle()
    }

    fun assertErrorVisible() {
        rule.onNodeWithTag("login_error_message").assertIsDisplayed()
    }

    fun assertLoadingVisible() {
        rule.onNodeWithTag("login_loading_indicator").assertIsDisplayed()
    }

    fun login(username: String, password: String) {
        enterUsername(username)
        enterPassword(password)
        tapLogin()
    }
}
