package com.fakestore.app.ui.screens.checkout

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.data.repository.IOrderRepository
import com.fakestore.app.domain.model.CartItem
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class CheckoutViewModel @Inject constructor(
    private val cartRepository: ICartRepository,
    private val orderRepository: IOrderRepository
) : ViewModel() {

    private val _street = MutableStateFlow("")
    val street: StateFlow<String> = _street.asStateFlow()

    private val _city = MutableStateFlow("")
    val city: StateFlow<String> = _city.asStateFlow()

    private val _zip = MutableStateFlow("")
    val zip: StateFlow<String> = _zip.asStateFlow()

    private val _phone = MutableStateFlow("")
    val phone: StateFlow<String> = _phone.asStateFlow()

    private val _cashOnDelivery = MutableStateFlow(true)
    val cashOnDelivery: StateFlow<Boolean> = _cashOnDelivery.asStateFlow()

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()

    private val _orderPlaced = MutableStateFlow(false)
    val orderPlaced: StateFlow<Boolean> = _orderPlaced.asStateFlow()

    val cartItems: StateFlow<List<CartItem>> = cartRepository.cartItems

    val totalAmount: Double
        get() = cartRepository.getCartTotal()

    fun updateStreet(value: String) {
        _street.value = value
    }

    fun updateCity(value: String) {
        _city.value = value
    }

    fun updateZip(value: String) {
        _zip.value = value
    }

    fun updatePhone(value: String) {
        _phone.value = value
    }

    fun togglePaymentMethod() {
        _cashOnDelivery.value = !_cashOnDelivery.value
    }

    fun isFormValid(): Boolean {
        return _street.value.isNotBlank() &&
            _city.value.isNotBlank() &&
            _zip.value.isNotBlank() &&
            _phone.value.isNotBlank()
    }

    fun placeOrder() {
        if (!isFormValid()) return

        viewModelScope.launch {
            _isLoading.value = true
            delay(1500L)
            try {
                val items = cartItems.value
                val address = "${_street.value}, ${_city.value}, ${_zip.value}"
                orderRepository.placeOrder(
                    items = items,
                    totalAmount = totalAmount,
                    shippingAddress = address
                )
                cartRepository.clearCart()
                _orderPlaced.value = true
            } catch (_: Exception) {
                // Order placement failed silently
            } finally {
                _isLoading.value = false
            }
        }
    }
}
