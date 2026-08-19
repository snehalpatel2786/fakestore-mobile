package com.fakestore.app.ui.screens.home

import app.cash.turbine.test
import com.fakestore.app.data.repository.IFavoriteRepository
import com.fakestore.app.data.repository.IProductRepository
import com.fakestore.app.testutil.ProductFactory
import com.fakestore.app.testutil.TestDispatcherRule
import com.fakestore.app.util.Result
import com.google.common.truth.Truth.assertThat
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.mockk
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.RegisterExtension

@OptIn(ExperimentalCoroutinesApi::class)
class HomeViewModelTest {

    @JvmField
    @RegisterExtension
    val dispatcherRule = TestDispatcherRule()

    private lateinit var productRepository: IProductRepository
    private lateinit var favoriteRepository: IFavoriteRepository
    private lateinit var viewModel: HomeViewModel

    @BeforeEach
    fun setUp() {
        productRepository = mockk()
        favoriteRepository = mockk()
        every { favoriteRepository.getFavorites() } returns flowOf(emptyList())
    }

    private fun createViewModel(): HomeViewModel {
        return HomeViewModel(productRepository, favoriteRepository)
    }

    @Test
    fun `initial state is Loading`() = runTest {
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns listOf("electronics")

        viewModel = createViewModel()

        viewModel.products.test {
            assertThat(awaitItem()).isInstanceOf(Result.Loading::class.java)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun `products loaded successfully emits Success`() = runTest {
        val products = ProductFactory.createList(3)
        coEvery { productRepository.getProducts(any()) } returns products
        coEvery { productRepository.getCategories() } returns listOf("electronics")

        viewModel = createViewModel()
        advanceUntilIdle()

        val state = viewModel.products.value
        assertThat(state).isInstanceOf(Result.Success::class.java)
        assertThat((state as Result.Success).data).hasSize(3)
    }

    @Test
    fun `products load failure emits Error`() = runTest {
        coEvery { productRepository.getProducts(any()) } throws RuntimeException("Network error")
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        val state = viewModel.products.value
        assertThat(state).isInstanceOf(Result.Error::class.java)
        assertThat((state as Result.Error).message).contains("Network error")
    }

    @Test
    fun `categories loaded with All prepended`() = runTest {
        coEvery { productRepository.getProducts(any()) } returns emptyList()
        coEvery { productRepository.getCategories() } returns listOf("electronics", "jewelery")

        viewModel = createViewModel()
        advanceUntilIdle()

        assertThat(viewModel.categories.value).containsExactly("All", "electronics", "jewelery")
    }

    @Test
    fun `selectCategory filters products by category`() = runTest {
        val electronicsProducts = ProductFactory.createByCategory("electronics", 2)
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns listOf("electronics")
        coEvery { productRepository.getProductsByCategory("electronics") } returns electronicsProducts

        viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.selectCategory("electronics")
        advanceUntilIdle()

        assertThat(viewModel.selectedCategory.value).isEqualTo("electronics")
        val state = viewModel.products.value as Result.Success
        assertThat(state.data).hasSize(2)
    }

    @Test
    fun `selectCategory All fetches all products`() = runTest {
        val allProducts = ProductFactory.createList(5)
        coEvery { productRepository.getProducts(any()) } returns allProducts
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.selectCategory("All")
        advanceUntilIdle()

        val state = viewModel.products.value as Result.Success
        assertThat(state.data).hasSize(5)
    }

    @Test
    fun `refreshProducts calls getProducts with forceRefresh`() = runTest {
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.refreshProducts()
        advanceUntilIdle()

        coVerify { productRepository.getProducts(forceRefresh = true) }
    }

    @Test
    fun `toggleFavorite calls removeFavorite when already favorited`() = runTest {
        every { favoriteRepository.getFavorites() } returns flowOf(listOf(1, 2))
        coEvery { favoriteRepository.removeFavorite(1) } returns Unit
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.toggleFavorite(1)
        advanceUntilIdle()

        coVerify { favoriteRepository.removeFavorite(1) }
    }

    @Test
    fun `toggleFavorite calls addFavorite when not favorited`() = runTest {
        coEvery { favoriteRepository.addFavorite(3) } returns Unit
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.toggleFavorite(3)
        advanceUntilIdle()

        coVerify { favoriteRepository.addFavorite(3) }
    }

    @Test
    fun `favoriteIds updated from repository`() = runTest {
        every { favoriteRepository.getFavorites() } returns flowOf(listOf(1, 3, 5))
        coEvery { productRepository.getProducts(any()) } returns ProductFactory.createList()
        coEvery { productRepository.getCategories() } returns emptyList()

        viewModel = createViewModel()
        advanceUntilIdle()

        assertThat(viewModel.favoriteIds.value).containsExactly(1, 3, 5)
    }
}
