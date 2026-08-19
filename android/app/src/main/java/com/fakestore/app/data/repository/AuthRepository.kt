package com.fakestore.app.data.repository

import android.content.SharedPreferences
import com.fakestore.app.data.remote.FakeStoreApi
import com.fakestore.app.data.remote.dto.LoginRequest
import com.fakestore.app.data.remote.dto.UserDto
import com.fakestore.app.domain.model.User
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AuthRepository @Inject constructor(
    private val api: FakeStoreApi,
    private val sharedPreferences: SharedPreferences
) : IAuthRepository {
    companion object {
        private const val KEY_TOKEN = "auth_token"
        private const val KEY_USER_ID = "user_id"
    }

    override suspend fun login(username: String, password: String): Result<User> {
        return try {
            val response = api.login(LoginRequest(username, password))
            sharedPreferences.edit().putString(KEY_TOKEN, response.token).apply()

            // Fake Store API doesn't return userId from login, so we use userId 1
            val userDto = api.getUser(1)
            val user = userDto.toDomain()
            sharedPreferences.edit().putInt(KEY_USER_ID, user.id).apply()

            Result.success(user)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    override suspend fun register(user: UserDto): Result<User> {
        return try {
            val registeredUser = api.registerUser(user)
            Result.success(registeredUser.toDomain())
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    override fun isLoggedIn(): Boolean {
        return sharedPreferences.getString(KEY_TOKEN, null) != null
    }

    override fun getToken(): String? {
        return sharedPreferences.getString(KEY_TOKEN, null)
    }

    override fun logout() {
        sharedPreferences.edit().clear().apply()
    }

    override fun getUserId(): Int? {
        val id = sharedPreferences.getInt(KEY_USER_ID, -1)
        return if (id != -1) id else null
    }
}
