package com.fakestore.app.data.repository

import com.fakestore.app.data.remote.FakeStoreApi
import com.fakestore.app.domain.model.Product
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ProductRepository @Inject constructor(
    private val api: FakeStoreApi
) {
    private var cachedProducts: List<Product>? = null

    suspend fun getProducts(forceRefresh: Boolean = false): List<Product> {
        if (!forceRefresh && cachedProducts != null) {
            return cachedProducts!!
        }
        val products = api.getProducts().map { it.toDomain() }
        cachedProducts = products
        return products
    }

    suspend fun getProduct(id: Int): Product {
        cachedProducts?.find { it.id == id }?.let { return it }
        return api.getProduct(id).toDomain()
    }

    suspend fun getCategories(): List<String> {
        return api.getCategories()
    }

    suspend fun getProductsByCategory(category: String): List<Product> {
        return api.getProductsByCategory(category).map { it.toDomain() }
    }
}
