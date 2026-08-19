package com.fakestore.app.data.repository

import com.fakestore.app.data.local.dao.OrderDao
import com.fakestore.app.data.local.entity.OrderEntity
import com.fakestore.app.domain.model.CartItem
import com.fakestore.app.domain.model.Order
import com.fakestore.app.domain.model.OrderStatus
import com.fakestore.app.domain.model.Product
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

@Serializable
private data class CartItemSerializable(
    val productId: Int,
    val title: String,
    val price: Double,
    val description: String,
    val category: String,
    val imageUrl: String,
    val ratingRate: Double,
    val ratingCount: Int,
    val quantity: Int
)

private fun CartItem.toSerializable() = CartItemSerializable(
    productId = product.id,
    title = product.title,
    price = product.price,
    description = product.description,
    category = product.category,
    imageUrl = product.imageUrl,
    ratingRate = product.ratingRate,
    ratingCount = product.ratingCount,
    quantity = quantity
)

private fun CartItemSerializable.toDomain() = CartItem(
    product = Product(
        id = productId,
        title = title,
        price = price,
        description = description,
        category = category,
        imageUrl = imageUrl,
        ratingRate = ratingRate,
        ratingCount = ratingCount
    ),
    quantity = quantity
)

@Singleton
class OrderRepository @Inject constructor(
    private val orderDao: OrderDao
) : IOrderRepository {
    private val json = Json { ignoreUnknownKeys = true }

    override suspend fun placeOrder(
        items: List<CartItem>,
        totalAmount: Double,
        shippingAddress: String
    ): Order {
        val orderId = UUID.randomUUID().toString()
        val date = System.currentTimeMillis()
        val itemsJson = json.encodeToString(items.map { it.toSerializable() })

        val entity = OrderEntity(
            id = orderId,
            itemsJson = itemsJson,
            totalAmount = totalAmount,
            date = date,
            status = OrderStatus.CONFIRMED.name,
            shippingAddress = shippingAddress
        )
        orderDao.insert(entity)

        return Order(
            id = orderId,
            items = items,
            totalAmount = totalAmount,
            date = date,
            status = OrderStatus.CONFIRMED,
            shippingAddress = shippingAddress
        )
    }

    override fun getOrders(): Flow<List<Order>> {
        return orderDao.getAll().map { entities ->
            entities.map { entity ->
                val items = json.decodeFromString<List<CartItemSerializable>>(entity.itemsJson)
                    .map { it.toDomain() }
                Order(
                    id = entity.id,
                    items = items,
                    totalAmount = entity.totalAmount,
                    date = entity.date,
                    status = OrderStatus.valueOf(entity.status),
                    shippingAddress = entity.shippingAddress
                )
            }
        }
    }
}
