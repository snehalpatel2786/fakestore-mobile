package com.fakestore.app.testutil

import com.fakestore.app.domain.model.CartItem

object CartItemFactory {

    fun create(
        productId: Int = 1,
        quantity: Int = 1,
        price: Double = 29.99
    ) = CartItem(
        product = ProductFactory.create(id = productId, price = price),
        quantity = quantity
    )

    fun createList(count: Int = 3): List<CartItem> {
        return (1..count).map {
            create(productId = it, quantity = it, price = 10.0 * it)
        }
    }
}
