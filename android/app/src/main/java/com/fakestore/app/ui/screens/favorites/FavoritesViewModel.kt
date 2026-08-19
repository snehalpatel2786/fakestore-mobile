package com.fakestore.app.ui.screens.favorites

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.repository.IFavoriteRepository
import com.fakestore.app.data.repository.IProductRepository
import com.fakestore.app.domain.model.Product
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class FavoritesViewModel @Inject constructor(
    private val favoriteRepository: IFavoriteRepository,
    private val productRepository: IProductRepository
) : ViewModel() {

    private val _favoriteProducts = MutableStateFlow<List<Product>>(emptyList())
    val favoriteProducts: StateFlow<List<Product>> = _favoriteProducts.asStateFlow()

    private val _favoriteIds = MutableStateFlow<Set<Int>>(emptySet())
    val favoriteIds: StateFlow<Set<Int>> = _favoriteIds.asStateFlow()

    init {
        viewModelScope.launch {
            favoriteRepository.getFavorites().collect { ids ->
                _favoriteIds.value = ids.toSet()
                val products = ids.mapNotNull { productId ->
                    try {
                        productRepository.getProduct(productId)
                    } catch (_: Exception) {
                        null
                    }
                }
                _favoriteProducts.value = products
            }
        }
    }

    fun toggleFavorite(productId: Int) {
        viewModelScope.launch {
            favoriteRepository.toggleFavorite(productId)
        }
    }
}
