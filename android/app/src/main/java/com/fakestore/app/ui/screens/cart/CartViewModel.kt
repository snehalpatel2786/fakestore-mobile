package com.fakestore.app.ui.screens.cart

import androidx.lifecycle.ViewModel
import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.domain.model.CartItem
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.StateFlow
import javax.inject.Inject

@HiltViewModel
class CartViewModel @Inject constructor(
    private val cartRepository: ICartRepository
) : ViewModel() {

    val cartItems: StateFlow<List<CartItem>> = cartRepository.cartItems

    val subtotal: Double
        get() = cartRepository.getCartTotal()

    fun updateQuantity(productId: Int, quantity: Int) {
        cartRepository.updateQuantity(productId, quantity)
    }

    fun removeItem(productId: Int) {
        cartRepository.removeFromCart(productId)
    }

    fun clearCart() {
        cartRepository.clearCart()
    }
}
