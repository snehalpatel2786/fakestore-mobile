package com.fakestore.app.data.remote.ai

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put
import kotlinx.serialization.json.putJsonArray
import kotlinx.serialization.json.putJsonObject

object AIToolDefinitions {

    val tools: List<ClaudeTool> = listOf(
        ClaudeTool(
            name = "search_products",
            description = "Search for products by keyword, category, or price range. Returns matching products with names, prices, ratings, and descriptions.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {
                    putJsonObject("query") {
                        put("type", "string")
                        put("description", "Search keyword to match against product titles and descriptions")
                    }
                    putJsonObject("category") {
                        put("type", "string")
                        put("description", "Filter by product category (e.g., electronics, jewelery, men's clothing, women's clothing)")
                    }
                    putJsonObject("max_price") {
                        put("type", "number")
                        put("description", "Maximum price filter")
                    }
                    putJsonObject("min_price") {
                        put("type", "number")
                        put("description", "Minimum price filter")
                    }
                }
                putJsonArray("required") { add(JsonPrimitive("query")) }
            }
        ),
        ClaudeTool(
            name = "get_product_details",
            description = "Get detailed information about a specific product by its ID, including full description, price, rating, and category.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {
                    putJsonObject("product_id") {
                        put("type", "integer")
                        put("description", "The product ID to look up")
                    }
                }
                putJsonArray("required") { add(JsonPrimitive("product_id")) }
            }
        ),
        ClaudeTool(
            name = "get_categories",
            description = "List all available product categories in the store.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {}
            }
        ),
        ClaudeTool(
            name = "add_to_cart",
            description = "Add a product to the user's shopping cart.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {
                    putJsonObject("product_id") {
                        put("type", "integer")
                        put("description", "The product ID to add")
                    }
                    putJsonObject("quantity") {
                        put("type", "integer")
                        put("description", "Number of items to add (default 1)")
                    }
                }
                putJsonArray("required") { add(JsonPrimitive("product_id")) }
            }
        ),
        ClaudeTool(
            name = "view_cart",
            description = "View the current contents of the user's shopping cart, including items, quantities, and total.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {}
            }
        ),
        ClaudeTool(
            name = "get_favorites",
            description = "View the user's favorited/wishlisted product IDs.",
            inputSchema = buildJsonObject {
                put("type", "object")
                putJsonObject("properties") {}
            }
        )
    )
}
