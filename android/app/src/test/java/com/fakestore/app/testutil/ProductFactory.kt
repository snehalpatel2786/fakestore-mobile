package com.fakestore.app.testutil

import com.fakestore.app.domain.model.Product

object ProductFactory {

    fun create(
        id: Int = 1,
        title: String = "Test Product $id",
        price: Double = 29.99,
        description: String = "A test product description",
        category: String = "electronics",
        imageUrl: String = "https://fakestoreapi.com/img/test.jpg",
        ratingRate: Double = 4.5,
        ratingCount: Int = 120
    ) = Product(
        id = id,
        title = title,
        price = price,
        description = description,
        category = category,
        imageUrl = imageUrl,
        ratingRate = ratingRate,
        ratingCount = ratingCount
    )

    fun createList(count: Int = 5): List<Product> {
        return (1..count).map { create(id = it, title = "Product $it") }
    }

    fun createByCategory(category: String, count: Int = 3): List<Product> {
        return (1..count).map {
            create(id = it, title = "$category Product $it", category = category)
        }
    }
}
