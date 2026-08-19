package com.fakestore.app.data.repository

import com.fakestore.app.data.remote.dto.UserDto
import com.fakestore.app.domain.model.User

interface IAuthRepository {
    suspend fun login(username: String, password: String): Result<User>
    suspend fun register(user: UserDto): Result<User>
    fun isLoggedIn(): Boolean
    fun getToken(): String?
    fun logout()
    fun getUserId(): Int?
}
