package com.fakestore.app.ui.screens.productdetail

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.data.repository.IFavoriteRepository
import com.fakestore.app.data.repository.IProductRepository
import com.fakestore.app.domain.model.Product
import com.fakestore.app.util.Result
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class ProductDetailViewModel @Inject constructor(
    private val productRepository: IProductRepository,
    private val cartRepository: ICartRepository,
    private val favoriteRepository: IFavoriteRepository,
    savedStateHandle: SavedStateHandle
) : ViewModel() {

    private val productId: Int = savedStateHandle.get<Int>("productId")
        ?: throw IllegalArgumentException("productId is required")

    private val _product = MutableStateFlow<Result<Product>>(Result.Loading)
    val product: StateFlow<Result<Product>> = _product.asStateFlow()

    private val _isFavorite = MutableStateFlow(false)
    val isFavorite: StateFlow<Boolean> = _isFavorite.asStateFlow()

    private val _quantityInCart = MutableStateFlow(0)
    val quantityInCart: StateFlow<Int> = _quantityInCart.asStateFlow()

    init {
        loadProduct()
        observeFavoriteStatus()
        observeCartQuantity()
    }

    private fun loadProduct() {
        viewModelScope.launch {
            _product.value = Result.Loading
            try {
                val productData = productRepository.getProduct(productId)
                _product.value = Result.Success(productData)
            } catch (e: Exception) {
                _product.value = Result.Error(e.message ?: "Failed to load product")
            }
        }
    }

    private fun observeFavoriteStatus() {
        viewModelScope.launch {
            favoriteRepository.isFavorite(productId).collect { favorite ->
                _isFavorite.value = favorite
            }
        }
    }

    private fun observeCartQuantity() {
        viewModelScope.launch {
            cartRepository.cartItems.collect { items ->
                val cartItem = items.find { it.product.id == productId }
                _quantityInCart.value = cartItem?.quantity ?: 0
            }
        }
    }

    fun addToCart() {
        val productState = _product.value
        if (productState is Result.Success) {
            cartRepository.addToCart(productState.data)
        }
    }

    fun toggleFavorite() {
        viewModelScope.launch {
            if (_isFavorite.value) {
                favoriteRepository.removeFavorite(productId)
            } else {
                favoriteRepository.addFavorite(productId)
            }
        }
    }

    fun updateQuantity(newQuantity: Int) {
        cartRepository.updateQuantity(productId, newQuantity)
    }
}
