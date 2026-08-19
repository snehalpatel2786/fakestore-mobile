package com.fakestore.app.data.repository

import com.fakestore.app.domain.model.CartItem
import com.fakestore.app.domain.model.Product
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.StateFlow

interface ICartRepository {
    val cartItems: StateFlow<List<CartItem>>
    fun getCartItemCount(): Flow<Int>
    fun addToCart(product: Product)
    fun removeFromCart(productId: Int)
    fun updateQuantity(productId: Int, quantity: Int)
    fun clearCart()
    fun getCartTotal(): Double
}
