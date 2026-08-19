package com.fakestore.app.data.remote.ai

import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.data.repository.IFavoriteRepository
import com.fakestore.app.data.repository.IProductRepository
import com.fakestore.app.domain.model.Product
import kotlinx.coroutines.flow.first
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.double
import kotlinx.serialization.json.doubleOrNull
import kotlinx.serialization.json.int
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonPrimitive
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AIToolExecutor @Inject constructor(
    private val productRepository: IProductRepository,
    private val cartRepository: ICartRepository,
    private val favoriteRepository: IFavoriteRepository
) {
    data class ToolResult(
        val json: String,
        val products: List<Product> = emptyList()
    )

    suspend fun execute(toolName: String, input: JsonObject): ToolResult {
        return when (toolName) {
            "search_products" -> searchProducts(input)
            "get_product_details" -> getProductDetails(input)
            "get_categories" -> getCategories()
            "add_to_cart" -> addToCart(input)
            "view_cart" -> viewCart()
            "get_favorites" -> getFavorites()
            else -> ToolResult("""{"error": "Unknown tool: $toolName"}""")
        }
    }

    private suspend fun searchProducts(input: JsonObject): ToolResult {
        val query = input["query"]?.jsonPrimitive?.content ?: ""
        val category = input["category"]?.jsonPrimitive?.content
        val maxPrice = input["max_price"]?.jsonPrimitive?.doubleOrNull
        val minPrice = input["min_price"]?.jsonPrimitive?.doubleOrNull

        var products = if (category != null) {
            productRepository.getProductsByCategory(category)
        } else {
            productRepository.getProducts()
        }

        if (query.isNotBlank()) {
            val lowerQuery = query.lowercase()
            products = products.filter {
                it.title.lowercase().contains(lowerQuery) ||
                    it.description.lowercase().contains(lowerQuery) ||
                    it.category.lowercase().contains(lowerQuery)
            }
        }

        if (minPrice != null) {
            products = products.filter { it.price >= minPrice }
        }
        if (maxPrice != null) {
            products = products.filter { it.price <= maxPrice }
        }

        val resultJson = buildString {
            append("""{"count": ${products.size}, "products": [""")
            products.take(10).forEachIndexed { index, p ->
                if (index > 0) append(",")
                append(productToJson(p))
            }
            append("]}")
        }
        return ToolResult(resultJson, products.take(10))
    }

    private suspend fun getProductDetails(input: JsonObject): ToolResult {
        val productId = input["product_id"]?.jsonPrimitive?.int ?: return ToolResult("""{"error": "Missing product_id"}""")
        return try {
            val product = productRepository.getProduct(productId)
            ToolResult(productToJson(product), listOf(product))
        } catch (e: Exception) {
            ToolResult("""{"error": "Product not found: ${e.message}"}""")
        }
    }

    private suspend fun getCategories(): ToolResult {
        val categories = productRepository.getCategories()
        val json = """{"categories": [${categories.joinToString(",") { "\"$it\"" }}]}"""
        return ToolResult(json)
    }

    private suspend fun addToCart(input: JsonObject): ToolResult {
        val productId = input["product_id"]?.jsonPrimitive?.int ?: return ToolResult("""{"error": "Missing product_id"}""")
        val quantity = input["quantity"]?.jsonPrimitive?.intOrNull ?: 1

        return try {
            val product = productRepository.getProduct(productId)
            repeat(quantity) { cartRepository.addToCart(product) }
            ToolResult(
                """{"success": true, "message": "Added ${quantity}x ${product.title} to cart", "product_id": $productId}""",
                listOf(product)
            )
        } catch (e: Exception) {
            ToolResult("""{"error": "Failed to add to cart: ${e.message}"}""")
        }
    }

    private suspend fun viewCart(): ToolResult {
        val items = cartRepository.cartItems.value
        val total = cartRepository.getCartTotal()
        val products = items.map { it.product }

        val json = buildString {
            append("""{"item_count": ${items.size}, "total": $total, "items": [""")
            items.forEachIndexed { index, item ->
                if (index > 0) append(",")
                append("""{"product_id": ${item.product.id}, "title": "${item.product.title}", "price": ${item.product.price}, "quantity": ${item.quantity}}""")
            }
            append("]}")
        }
        return ToolResult(json, products)
    }

    private suspend fun getFavorites(): ToolResult {
        val favoriteIds = favoriteRepository.getFavorites().first()
        val products = favoriteIds.mapNotNull { id ->
            try { productRepository.getProduct(id) } catch (_: Exception) { null }
        }

        val json = buildString {
            append("""{"count": ${products.size}, "favorites": [""")
            products.forEachIndexed { index, p ->
                if (index > 0) append(",")
                append(productToJson(p))
            }
            append("]}")
        }
        return ToolResult(json, products)
    }

    private fun productToJson(p: Product): String {
        val escapedTitle = p.title.replace("\"", "\\\"")
        val escapedDesc = p.description.replace("\"", "\\\"").take(200)
        return """{"id": ${p.id}, "title": "$escapedTitle", "price": ${p.price}, "category": "${p.category}", "rating": ${p.ratingRate}, "rating_count": ${p.ratingCount}, "description": "$escapedDesc", "image": "${p.imageUrl}"}"""
    }
}
