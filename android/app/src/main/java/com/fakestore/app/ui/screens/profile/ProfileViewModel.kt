package com.fakestore.app.ui.screens.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.remote.FakeStoreApi
import com.fakestore.app.data.repository.AuthRepository
import com.fakestore.app.data.repository.ProductRepository
import com.fakestore.app.domain.model.User
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class ProfileViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val productRepository: ProductRepository,
    private val api: FakeStoreApi
) : ViewModel() {

    private val _isLoggedIn = MutableStateFlow(authRepository.isLoggedIn())
    val isLoggedIn: StateFlow<Boolean> = _isLoggedIn.asStateFlow()

    private val _user = MutableStateFlow<User?>(null)
    val user: StateFlow<User?> = _user.asStateFlow()

    init {
        if (authRepository.isLoggedIn()) {
            fetchUserData()
        }
    }

    private fun fetchUserData() {
        viewModelScope.launch {
            try {
                val userId = authRepository.getUserId() ?: return@launch
                val userDto = api.getUser(userId)
                _user.value = userDto.toDomain()
            } catch (_: Exception) {
                // User data fetch failed silently
            }
        }
    }

    fun logout() {
        authRepository.logout()
        _isLoggedIn.value = false
        _user.value = null
    }
}
