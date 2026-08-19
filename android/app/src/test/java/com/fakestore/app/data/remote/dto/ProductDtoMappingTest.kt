package com.fakestore.app.data.remote.dto

import com.google.common.truth.Truth.assertThat
import org.junit.jupiter.api.Test

class ProductDtoMappingTest {

    @Test
    fun `toDomain maps all fields correctly`() {
        val dto = ProductDto(
            id = 1,
            title = "Fjallraven Backpack",
            price = 109.95,
            description = "Your perfect pack",
            category = "men's clothing",
            image = "https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg",
            rating = RatingDto(rate = 3.9, count = 120)
        )

        val product = dto.toDomain()

        assertThat(product.id).isEqualTo(1)
        assertThat(product.title).isEqualTo("Fjallraven Backpack")
        assertThat(product.price).isEqualTo(109.95)
        assertThat(product.description).isEqualTo("Your perfect pack")
        assertThat(product.category).isEqualTo("men's clothing")
        assertThat(product.imageUrl).isEqualTo("https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg")
        assertThat(product.ratingRate).isEqualTo(3.9)
        assertThat(product.ratingCount).isEqualTo(120)
    }

    @Test
    fun `toDomain maps image field to imageUrl`() {
        val dto = ProductDto(
            id = 2,
            title = "T-Shirt",
            price = 22.3,
            description = "Slim fit",
            category = "men's clothing",
            image = "https://fakestoreapi.com/img/shirt.jpg",
            rating = RatingDto(rate = 4.1, count = 259)
        )

        val product = dto.toDomain()

        assertThat(product.imageUrl).isEqualTo("https://fakestoreapi.com/img/shirt.jpg")
    }

    @Test
    fun `toDomain maps rating nested object to flat fields`() {
        val dto = ProductDto(
            id = 3,
            title = "Gold Earrings",
            price = 695.0,
            description = "Gold plated",
            category = "jewelery",
            image = "https://fakestoreapi.com/img/earrings.jpg",
            rating = RatingDto(rate = 4.6, count = 400)
        )

        val product = dto.toDomain()

        assertThat(product.ratingRate).isEqualTo(4.6)
        assertThat(product.ratingCount).isEqualTo(400)
    }

    @Test
    fun `toDomain handles zero rating`() {
        val dto = ProductDto(
            id = 4,
            title = "New Product",
            price = 10.0,
            description = "Brand new",
            category = "electronics",
            image = "https://fakestoreapi.com/img/new.jpg",
            rating = RatingDto(rate = 0.0, count = 0)
        )

        val product = dto.toDomain()

        assertThat(product.ratingRate).isEqualTo(0.0)
        assertThat(product.ratingCount).isEqualTo(0)
    }
}
