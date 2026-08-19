package com.fakestore.app.data.repository

import app.cash.turbine.test
import com.fakestore.app.testutil.ProductFactory
import com.google.common.truth.Truth.assertThat
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test

class CartRepositoryTest {

    private lateinit var repository: CartRepository

    @BeforeEach
    fun setUp() {
        repository = CartRepository()
    }

    @Test
    fun `initial cart is empty`() = runTest {
        repository.cartItems.test {
            assertThat(awaitItem()).isEmpty()
        }
    }

    @Test
    fun `addToCart adds new item with quantity 1`() = runTest {
        val product = ProductFactory.create(id = 1)

        repository.addToCart(product)

        val items = repository.cartItems.value
        assertThat(items).hasSize(1)
        assertThat(items[0].product.id).isEqualTo(1)
        assertThat(items[0].quantity).isEqualTo(1)
    }

    @Test
    fun `addToCart same product increments quantity`() = runTest {
        val product = ProductFactory.create(id = 1)

        repository.addToCart(product)
        repository.addToCart(product)

        val items = repository.cartItems.value
        assertThat(items).hasSize(1)
        assertThat(items[0].quantity).isEqualTo(2)
    }

    @Test
    fun `addToCart different products creates separate items`() = runTest {
        val product1 = ProductFactory.create(id = 1)
        val product2 = ProductFactory.create(id = 2)

        repository.addToCart(product1)
        repository.addToCart(product2)

        val items = repository.cartItems.value
        assertThat(items).hasSize(2)
    }

    @Test
    fun `removeFromCart removes the item`() = runTest {
        val product = ProductFactory.create(id = 1)
        repository.addToCart(product)

        repository.removeFromCart(1)

        assertThat(repository.cartItems.value).isEmpty()
    }

    @Test
    fun `removeFromCart with non-existent id does nothing`() = runTest {
        val product = ProductFactory.create(id = 1)
        repository.addToCart(product)

        repository.removeFromCart(999)

        assertThat(repository.cartItems.value).hasSize(1)
    }

    @Test
    fun `updateQuantity changes item quantity`() = runTest {
        val product = ProductFactory.create(id = 1)
        repository.addToCart(product)

        repository.updateQuantity(1, 5)

        assertThat(repository.cartItems.value[0].quantity).isEqualTo(5)
    }

    @Test
    fun `updateQuantity with zero removes item`() = runTest {
        val product = ProductFactory.create(id = 1)
        repository.addToCart(product)

        repository.updateQuantity(1, 0)

        assertThat(repository.cartItems.value).isEmpty()
    }

    @Test
    fun `updateQuantity with negative removes item`() = runTest {
        val product = ProductFactory.create(id = 1)
        repository.addToCart(product)

        repository.updateQuantity(1, -1)

        assertThat(repository.cartItems.value).isEmpty()
    }

    @Test
    fun `clearCart empties the cart`() = runTest {
        repository.addToCart(ProductFactory.create(id = 1))
        repository.addToCart(ProductFactory.create(id = 2))

        repository.clearCart()

        assertThat(repository.cartItems.value).isEmpty()
    }

    @Test
    fun `getCartTotal calculates total correctly`() = runTest {
        repository.addToCart(ProductFactory.create(id = 1, price = 10.0))
        repository.addToCart(ProductFactory.create(id = 2, price = 20.0))

        assertThat(repository.getCartTotal()).isEqualTo(30.0)
    }

    @Test
    fun `getCartTotal accounts for quantity`() = runTest {
        repository.addToCart(ProductFactory.create(id = 1, price = 10.0))
        repository.addToCart(ProductFactory.create(id = 1, price = 10.0))

        assertThat(repository.getCartTotal()).isEqualTo(20.0)
    }

    @Test
    fun `getCartTotal returns zero for empty cart`() {
        assertThat(repository.getCartTotal()).isEqualTo(0.0)
    }

    @Test
    fun `getCartItemCount emits total quantity`() = runTest {
        repository.getCartItemCount().test {
            assertThat(awaitItem()).isEqualTo(0)

            repository.addToCart(ProductFactory.create(id = 1))
            assertThat(awaitItem()).isEqualTo(1)

            repository.addToCart(ProductFactory.create(id = 1))
            assertThat(awaitItem()).isEqualTo(2)

            repository.addToCart(ProductFactory.create(id = 2))
            assertThat(awaitItem()).isEqualTo(3)

            cancelAndIgnoreRemainingEvents()
        }
    }
}
