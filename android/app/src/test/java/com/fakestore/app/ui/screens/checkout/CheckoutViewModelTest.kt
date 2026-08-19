package com.fakestore.app.ui.screens.checkout

import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.data.repository.IOrderRepository
import com.fakestore.app.domain.model.Order
import com.fakestore.app.domain.model.OrderStatus
import com.fakestore.app.testutil.CartItemFactory
import com.fakestore.app.testutil.TestDispatcherRule
import com.google.common.truth.Truth.assertThat
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.RegisterExtension

@OptIn(ExperimentalCoroutinesApi::class)
class CheckoutViewModelTest {

    @JvmField
    @RegisterExtension
    val dispatcherRule = TestDispatcherRule()

    private lateinit var cartRepository: ICartRepository
    private lateinit var orderRepository: IOrderRepository
    private lateinit var viewModel: CheckoutViewModel

    private val cartItems = CartItemFactory.createList(2)
    private val cartItemsFlow = MutableStateFlow(cartItems)

    @BeforeEach
    fun setUp() {
        cartRepository = mockk(relaxed = true)
        orderRepository = mockk(relaxed = true)
        every { cartRepository.cartItems } returns cartItemsFlow
        every { cartRepository.getCartTotal() } returns 50.0
        viewModel = CheckoutViewModel(cartRepository, orderRepository)
    }

    @Test
    fun `initial form fields are empty`() {
        assertThat(viewModel.street.value).isEmpty()
        assertThat(viewModel.city.value).isEmpty()
        assertThat(viewModel.zip.value).isEmpty()
        assertThat(viewModel.phone.value).isEmpty()
    }

    @Test
    fun `initial cashOnDelivery is true`() {
        assertThat(viewModel.cashOnDelivery.value).isTrue()
    }

    @Test
    fun `updateStreet updates state`() {
        viewModel.updateStreet("123 Main St")
        assertThat(viewModel.street.value).isEqualTo("123 Main St")
    }

    @Test
    fun `updateCity updates state`() {
        viewModel.updateCity("Springfield")
        assertThat(viewModel.city.value).isEqualTo("Springfield")
    }

    @Test
    fun `updateZip updates state`() {
        viewModel.updateZip("62701")
        assertThat(viewModel.zip.value).isEqualTo("62701")
    }

    @Test
    fun `updatePhone updates state`() {
        viewModel.updatePhone("555-1234")
        assertThat(viewModel.phone.value).isEqualTo("555-1234")
    }

    @Test
    fun `togglePaymentMethod flips cashOnDelivery`() {
        assertThat(viewModel.cashOnDelivery.value).isTrue()
        viewModel.togglePaymentMethod()
        assertThat(viewModel.cashOnDelivery.value).isFalse()
        viewModel.togglePaymentMethod()
        assertThat(viewModel.cashOnDelivery.value).isTrue()
    }

    @Test
    fun `isFormValid returns false when any field is blank`() {
        viewModel.updateStreet("123 Main")
        viewModel.updateCity("Springfield")
        viewModel.updateZip("62701")
        assertThat(viewModel.isFormValid()).isFalse()
    }

    @Test
    fun `isFormValid returns true when all fields filled`() {
        viewModel.updateStreet("123 Main")
        viewModel.updateCity("Springfield")
        viewModel.updateZip("62701")
        viewModel.updatePhone("555-1234")
        assertThat(viewModel.isFormValid()).isTrue()
    }

    @Test
    fun `placeOrder does nothing when form is invalid`() = runTest {
        viewModel.placeOrder()
        advanceUntilIdle()

        coVerify(exactly = 0) { orderRepository.placeOrder(any(), any(), any()) }
    }

    @Test
    fun `placeOrder sets isLoading during order processing`() = runTest {
        val order = Order(
            id = "test-id",
            items = cartItems,
            totalAmount = 50.0,
            date = System.currentTimeMillis(),
            status = OrderStatus.CONFIRMED,
            shippingAddress = "123 Main, Springfield, 62701"
        )
        coEvery { orderRepository.placeOrder(any(), any(), any()) } returns order

        viewModel.updateStreet("123 Main")
        viewModel.updateCity("Springfield")
        viewModel.updateZip("62701")
        viewModel.updatePhone("555-1234")

        viewModel.placeOrder()

        assertThat(viewModel.isLoading.value).isTrue()

        advanceTimeBy(2000)
        advanceUntilIdle()

        assertThat(viewModel.isLoading.value).isFalse()
    }

    @Test
    fun `placeOrder success sets orderPlaced and clears cart`() = runTest {
        val order = Order(
            id = "test-id",
            items = cartItems,
            totalAmount = 50.0,
            date = System.currentTimeMillis(),
            status = OrderStatus.CONFIRMED,
            shippingAddress = "123 Main, Springfield, 62701"
        )
        coEvery { orderRepository.placeOrder(any(), any(), any()) } returns order

        viewModel.updateStreet("123 Main")
        viewModel.updateCity("Springfield")
        viewModel.updateZip("62701")
        viewModel.updatePhone("555-1234")

        viewModel.placeOrder()
        advanceTimeBy(2000)
        advanceUntilIdle()

        assertThat(viewModel.orderPlaced.value).isTrue()
        verify { cartRepository.clearCart() }
    }

    @Test
    fun `placeOrder constructs address from form fields`() = runTest {
        val order = Order(
            id = "test-id",
            items = cartItems,
            totalAmount = 50.0,
            date = System.currentTimeMillis(),
            status = OrderStatus.CONFIRMED,
            shippingAddress = "123 Main, Springfield, 62701"
        )
        coEvery { orderRepository.placeOrder(any(), any(), any()) } returns order

        viewModel.updateStreet("123 Main")
        viewModel.updateCity("Springfield")
        viewModel.updateZip("62701")
        viewModel.updatePhone("555-1234")

        viewModel.placeOrder()
        advanceTimeBy(2000)
        advanceUntilIdle()

        coVerify {
            orderRepository.placeOrder(
                items = any(),
                totalAmount = 50.0,
                shippingAddress = "123 Main, Springfield, 62701"
            )
        }
    }

    @Test
    fun `totalAmount delegates to repository getCartTotal`() {
        assertThat(viewModel.totalAmount).isEqualTo(50.0)
    }
}
