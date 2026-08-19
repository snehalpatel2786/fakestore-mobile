package com.fakestore.app.data.repository

import com.fakestore.app.domain.model.CartItem
import com.fakestore.app.domain.model.Order
import kotlinx.coroutines.flow.Flow

interface IOrderRepository {
    suspend fun placeOrder(
        items: List<CartItem>,
        totalAmount: Double,
        shippingAddress: String
    ): Order
    fun getOrders(): Flow<List<Order>>
}
