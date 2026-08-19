package com.fakestore.app.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "orders")
data class OrderEntity(
    @PrimaryKey
    val id: String,
    val itemsJson: String,
    val totalAmount: Double,
    val date: Long,
    val status: String,
    val shippingAddress: String
)
