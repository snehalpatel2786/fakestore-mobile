package com.fakestore.app.data.repository

import com.fakestore.app.data.remote.FakeStoreApi
import com.fakestore.app.data.remote.dto.ProductDto
import com.fakestore.app.data.remote.dto.RatingDto
import com.google.common.truth.Truth.assertThat
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test

class ProductRepositoryTest {

    private lateinit var api: FakeStoreApi
    private lateinit var repository: ProductRepository

    private val sampleDtos = listOf(
        ProductDto(
            id = 1,
            title = "Backpack",
            price = 109.95,
            description = "A backpack",
            category = "men's clothing",
            image = "https://img.com/1.jpg",
            rating = RatingDto(rate = 3.9, count = 120)
        ),
        ProductDto(
            id = 2,
            title = "T-Shirt",
            price = 22.3,
            description = "A shirt",
            category = "men's clothing",
            image = "https://img.com/2.jpg",
            rating = RatingDto(rate = 4.1, count = 259)
        )
    )

    @BeforeEach
    fun setUp() {
        api = mockk()
        repository = ProductRepository(api)
    }

    @Test
    fun `getProducts fetches from API on first call`() = runTest {
        coEvery { api.getProducts() } returns sampleDtos

        val products = repository.getProducts()

        assertThat(products).hasSize(2)
        assertThat(products[0].title).isEqualTo("Backpack")
        coVerify(exactly = 1) { api.getProducts() }
    }

    @Test
    fun `getProducts returns cached results on second call`() = runTest {
        coEvery { api.getProducts() } returns sampleDtos

        repository.getProducts()
        repository.getProducts()

        coVerify(exactly = 1) { api.getProducts() }
    }

    @Test
    fun `getProducts with forceRefresh bypasses cache`() = runTest {
        coEvery { api.getProducts() } returns sampleDtos

        repository.getProducts()
        repository.getProducts(forceRefresh = true)

        coVerify(exactly = 2) { api.getProducts() }
    }

    @Test
    fun `getProduct returns from cache if available`() = runTest {
        coEvery { api.getProducts() } returns sampleDtos

        repository.getProducts()
        val product = repository.getProduct(1)

        assertThat(product.title).isEqualTo("Backpack")
        coVerify(exactly = 0) { api.getProduct(any()) }
    }

    @Test
    fun `getProduct calls API if not in cache`() = runTest {
        coEvery { api.getProduct(1) } returns sampleDtos[0]

        val product = repository.getProduct(1)

        assertThat(product.title).isEqualTo("Backpack")
        coVerify(exactly = 1) { api.getProduct(1) }
    }

    @Test
    fun `getCategories delegates to API`() = runTest {
        val categories = listOf("electronics", "jewelery", "men's clothing")
        coEvery { api.getCategories() } returns categories

        val result = repository.getCategories()

        assertThat(result).isEqualTo(categories)
    }

    @Test
    fun `getProductsByCategory delegates to API and maps`() = runTest {
        coEvery { api.getProductsByCategory("electronics") } returns listOf(sampleDtos[0])

        val result = repository.getProductsByCategory("electronics")

        assertThat(result).hasSize(1)
        assertThat(result[0].id).isEqualTo(1)
    }

    @Test
    fun `getProducts maps DTO image to domain imageUrl`() = runTest {
        coEvery { api.getProducts() } returns sampleDtos

        val products = repository.getProducts()

        assertThat(products[0].imageUrl).isEqualTo("https://img.com/1.jpg")
    }

    @Test
    fun `getProducts propagates API exceptions`() = runTest {
        coEvery { api.getProducts() } throws RuntimeException("Network error")

        val result = runCatching { repository.getProducts() }

        assertThat(result.isFailure).isTrue()
        assertThat(result.exceptionOrNull()).hasMessageThat().contains("Network error")
    }
}
