package com.fakestore.app.ui.screens.cart

import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.testutil.CartItemFactory
import com.fakestore.app.testutil.TestDispatcherRule
import com.google.common.truth.Truth.assertThat
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.RegisterExtension

class CartViewModelTest {

    @JvmField
    @RegisterExtension
    val dispatcherRule = TestDispatcherRule()

    private lateinit var cartRepository: ICartRepository
    private lateinit var viewModel: CartViewModel

    private val cartItemsFlow = MutableStateFlow(CartItemFactory.createList(2))

    @BeforeEach
    fun setUp() {
        cartRepository = mockk(relaxed = true)
        every { cartRepository.cartItems } returns cartItemsFlow
        every { cartRepository.getCartTotal() } returns 30.0
        viewModel = CartViewModel(cartRepository)
    }

    @Test
    fun `cartItems exposes repository cartItems`() = runTest {
        assertThat(viewModel.cartItems.value).hasSize(2)
    }

    @Test
    fun `subtotal delegates to repository getCartTotal`() {
        assertThat(viewModel.subtotal).isEqualTo(30.0)
    }

    @Test
    fun `updateQuantity delegates to repository`() {
        viewModel.updateQuantity(1, 5)
        verify { cartRepository.updateQuantity(1, 5) }
    }

    @Test
    fun `removeItem delegates to repository removeFromCart`() {
        viewModel.removeItem(1)
        verify { cartRepository.removeFromCart(1) }
    }

    @Test
    fun `clearCart delegates to repository`() {
        viewModel.clearCart()
        verify { cartRepository.clearCart() }
    }
}
