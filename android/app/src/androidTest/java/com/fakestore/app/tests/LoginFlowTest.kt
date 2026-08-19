package com.fakestore.app.tests

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import com.fakestore.app.MainActivity
import com.fakestore.app.pageobjects.LoginPageObject
import com.fakestore.app.pageobjects.NavigationPageObject
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import org.junit.Before
import org.junit.Rule
import org.junit.Test

@HiltAndroidTest
class LoginFlowTest {

    @get:Rule(order = 0)
    val hiltRule = HiltAndroidRule(this)

    @get:Rule(order = 1)
    val composeRule = createAndroidComposeRule<MainActivity>()

    private lateinit var nav: NavigationPageObject
    private lateinit var login: LoginPageObject

    @Before
    fun setup() {
        hiltRule.inject()
        nav = NavigationPageObject(composeRule)
        login = LoginPageObject(composeRule)
    }

    @Test
    fun profileTab_showsLoginButton_whenNotLoggedIn() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").assertIsDisplayed()
    }

    @Test
    fun tapLogin_showsLoginScreen() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").performClick()
        login.assertScreenVisible()
    }

    @Test
    fun loginWithDemoCredentials_showsProfile() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").performClick()
        login.tapUseDemoCredentials()
        login.tapLogin()

        // Wait for profile to show user info
        nav.waitForNode("profile_user_name", timeoutMs = 10000)
        composeRule.onNodeWithTag("profile_user_name").assertIsDisplayed()
    }

    @Test
    fun loginWithInvalidCredentials_showsError() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").performClick()
        login.login("invalid_user", "wrong_pass")

        nav.waitForNode("login_error_message", timeoutMs = 10000)
        login.assertErrorVisible()
    }

    @Test
    fun tapRegisterLink_navigatesToRegister() {
        nav.tapProfileTab()
        composeRule.onNodeWithTag("profile_login_button").performClick()
        login.tapRegisterLink()
        composeRule.onNodeWithTag("register_button").assertIsDisplayed()
    }
}
