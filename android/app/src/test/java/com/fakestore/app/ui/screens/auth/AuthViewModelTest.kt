package com.fakestore.app.ui.screens.auth

import com.fakestore.app.data.repository.IAuthRepository
import com.fakestore.app.domain.model.User
import com.fakestore.app.testutil.TestDispatcherRule
import com.fakestore.app.util.Result
import com.google.common.truth.Truth.assertThat
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.mockk
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.RegisterExtension

@OptIn(ExperimentalCoroutinesApi::class)
class AuthViewModelTest {

    @JvmField
    @RegisterExtension
    val dispatcherRule = TestDispatcherRule()

    private lateinit var authRepository: IAuthRepository
    private lateinit var viewModel: AuthViewModel

    private val testUser = User(
        id = 1,
        email = "test@example.com",
        username = "testuser",
        firstName = "Test",
        lastName = "User",
        phone = "1234567890"
    )

    @BeforeEach
    fun setUp() {
        authRepository = mockk(relaxed = true)
        every { authRepository.isLoggedIn() } returns false
        viewModel = AuthViewModel(authRepository)
    }

    @Test
    fun `initial login result is null`() {
        assertThat(viewModel.loginResult.value).isNull()
    }

    @Test
    fun `initial isLoggedIn reflects repository state`() {
        assertThat(viewModel.isLoggedIn.value).isFalse()
    }

    @Test
    fun `updateUsername updates username state`() {
        viewModel.updateUsername("newuser")
        assertThat(viewModel.username.value).isEqualTo("newuser")
    }

    @Test
    fun `updatePassword updates password state`() {
        viewModel.updatePassword("secret123")
        assertThat(viewModel.password.value).isEqualTo("secret123")
    }

    @Test
    fun `login success updates loginResult and isLoggedIn`() = runTest {
        coEvery {
            authRepository.login("testuser", "password")
        } returns kotlin.Result.success(testUser)

        viewModel.updateUsername("testuser")
        viewModel.updatePassword("password")
        viewModel.login()
        advanceUntilIdle()

        val result = viewModel.loginResult.value
        assertThat(result).isInstanceOf(Result.Success::class.java)
        assertThat((result as Result.Success).data.username).isEqualTo("testuser")
        assertThat(viewModel.isLoggedIn.value).isTrue()
    }

    @Test
    fun `login failure updates loginResult with error`() = runTest {
        coEvery {
            authRepository.login("baduser", "badpass")
        } returns kotlin.Result.failure(RuntimeException("Invalid credentials"))

        viewModel.updateUsername("baduser")
        viewModel.updatePassword("badpass")
        viewModel.login()
        advanceUntilIdle()

        val result = viewModel.loginResult.value
        assertThat(result).isInstanceOf(Result.Error::class.java)
        assertThat((result as Result.Error).message).contains("Invalid credentials")
    }

    @Test
    fun `login shows Loading state during API call`() = runTest {
        coEvery {
            authRepository.login(any(), any())
        } returns kotlin.Result.success(testUser)

        viewModel.updateUsername("user")
        viewModel.updatePassword("pass")
        viewModel.login()

        assertThat(viewModel.loginResult.value).isInstanceOf(Result.Loading::class.java)

        advanceUntilIdle()
    }

    @Test
    fun `register calls repository with correct UserDto`() = runTest {
        coEvery { authRepository.register(any()) } returns kotlin.Result.success(testUser)

        viewModel.updateRegisterFirstname("Test")
        viewModel.updateRegisterLastname("User")
        viewModel.updateRegisterEmail("test@example.com")
        viewModel.updateRegisterUsername("testuser")
        viewModel.updateRegisterPassword("pass123")
        viewModel.updateRegisterPhone("555-1234")
        viewModel.register()
        advanceUntilIdle()

        coVerify { authRepository.register(match { it.username == "testuser" }) }
        val result = viewModel.registerResult.value
        assertThat(result).isInstanceOf(Result.Success::class.java)
    }

    @Test
    fun `clearLoginResult resets to null`() = runTest {
        coEvery {
            authRepository.login(any(), any())
        } returns kotlin.Result.success(testUser)

        viewModel.login()
        advanceUntilIdle()

        viewModel.clearLoginResult()

        assertThat(viewModel.loginResult.value).isNull()
    }

    @Test
    fun `clearRegisterResult resets to null`() = runTest {
        coEvery { authRepository.register(any()) } returns kotlin.Result.success(testUser)

        viewModel.register()
        advanceUntilIdle()

        viewModel.clearRegisterResult()

        assertThat(viewModel.registerResult.value).isNull()
    }
}
