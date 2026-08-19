package com.fakestore.app.domain.model

import java.util.UUID

enum class OrderStatus {
    PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED
}

data class Order(
    val id: String = UUID.randomUUID().toString(),
    val items: List<CartItem>,
    val totalAmount: Double,
    val date: Long = System.currentTimeMillis(),
    val status: OrderStatus = OrderStatus.CONFIRMED,
    val shippingAddress: String
)
