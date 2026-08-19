package com.fakestore.app.data.repository

import com.fakestore.app.domain.model.Product

interface IProductRepository {
    suspend fun getProducts(forceRefresh: Boolean = false): List<Product>
    suspend fun getProduct(id: Int): Product
    suspend fun getCategories(): List<String>
    suspend fun getProductsByCategory(category: String): List<Product>
}
