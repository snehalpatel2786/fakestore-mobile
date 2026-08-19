package com.fakestore.app.ui.screens.auth

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.remote.dto.AddressDto
import com.fakestore.app.data.remote.dto.GeoDto
import com.fakestore.app.data.remote.dto.NameDto
import com.fakestore.app.data.remote.dto.UserDto
import com.fakestore.app.data.repository.IAuthRepository
import com.fakestore.app.domain.model.User
import com.fakestore.app.util.Result
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AuthViewModel @Inject constructor(
    private val authRepository: IAuthRepository
) : ViewModel() {

    private val _username = MutableStateFlow("")
    val username: StateFlow<String> = _username.asStateFlow()

    private val _password = MutableStateFlow("")
    val password: StateFlow<String> = _password.asStateFlow()

    private val _registerFirstname = MutableStateFlow("")
    val registerFirstname: StateFlow<String> = _registerFirstname.asStateFlow()

    private val _registerLastname = MutableStateFlow("")
    val registerLastname: StateFlow<String> = _registerLastname.asStateFlow()

    private val _registerEmail = MutableStateFlow("")
    val registerEmail: StateFlow<String> = _registerEmail.asStateFlow()

    private val _registerUsername = MutableStateFlow("")
    val registerUsername: StateFlow<String> = _registerUsername.asStateFlow()

    private val _registerPassword = MutableStateFlow("")
    val registerPassword: StateFlow<String> = _registerPassword.asStateFlow()

    private val _registerPhone = MutableStateFlow("")
    val registerPhone: StateFlow<String> = _registerPhone.asStateFlow()

    private val _loginResult = MutableStateFlow<Result<User>?>(null)
    val loginResult: StateFlow<Result<User>?> = _loginResult.asStateFlow()

    private val _registerResult = MutableStateFlow<Result<User>?>(null)
    val registerResult: StateFlow<Result<User>?> = _registerResult.asStateFlow()

    private val _isLoggedIn = MutableStateFlow(authRepository.isLoggedIn())
    val isLoggedIn: StateFlow<Boolean> = _isLoggedIn.asStateFlow()

    fun updateUsername(value: String) {
        _username.value = value
    }

    fun updatePassword(value: String) {
        _password.value = value
    }

    fun updateRegisterFirstname(value: String) {
        _registerFirstname.value = value
    }

    fun updateRegisterLastname(value: String) {
        _registerLastname.value = value
    }

    fun updateRegisterEmail(value: String) {
        _registerEmail.value = value
    }

    fun updateRegisterUsername(value: String) {
        _registerUsername.value = value
    }

    fun updateRegisterPassword(value: String) {
        _registerPassword.value = value
    }

    fun updateRegisterPhone(value: String) {
        _registerPhone.value = value
    }

    fun login() {
        viewModelScope.launch {
            _loginResult.value = Result.Loading
            val result = authRepository.login(_username.value, _password.value)
            result.fold(
                onSuccess = { user ->
                    _loginResult.value = Result.Success(user)
                    _isLoggedIn.value = true
                },
                onFailure = { exception ->
                    _loginResult.value = Result.Error(
                        exception.message ?: "Login failed"
                    )
                }
            )
        }
    }

    fun register() {
        viewModelScope.launch {
            _registerResult.value = Result.Loading
            val userDto = UserDto(
                id = 0,
                email = _registerEmail.value,
                username = _registerUsername.value,
                password = _registerPassword.value,
                name = NameDto(
                    firstname = _registerFirstname.value,
                    lastname = _registerLastname.value
                ),
                address = AddressDto(
                    city = "",
                    street = "",
                    number = 0,
                    zipcode = "",
                    geolocation = GeoDto(lat = "0", long = "0")
                ),
                phone = _registerPhone.value
            )
            val result = authRepository.register(userDto)
            result.fold(
                onSuccess = { user ->
                    _registerResult.value = Result.Success(user)
                },
                onFailure = { exception ->
                    _registerResult.value = Result.Error(
                        exception.message ?: "Registration failed"
                    )
                }
            )
        }
    }

    fun clearLoginResult() {
        _loginResult.value = null
    }

    fun clearRegisterResult() {
        _registerResult.value = null
    }
}
