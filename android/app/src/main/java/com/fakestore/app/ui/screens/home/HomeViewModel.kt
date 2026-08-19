package com.fakestore.app.ui.screens.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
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
class HomeViewModel @Inject constructor(
    private val productRepository: IProductRepository,
    private val favoriteRepository: IFavoriteRepository
) : ViewModel() {

    private val _products = MutableStateFlow<Result<List<Product>>>(Result.Loading)
    val products: StateFlow<Result<List<Product>>> = _products.asStateFlow()

    private val _categories = MutableStateFlow<List<String>>(listOf("All"))
    val categories: StateFlow<List<String>> = _categories.asStateFlow()

    private val _selectedCategory = MutableStateFlow("All")
    val selectedCategory: StateFlow<String> = _selectedCategory.asStateFlow()

    private val _favoriteIds = MutableStateFlow<Set<Int>>(emptySet())
    val favoriteIds: StateFlow<Set<Int>> = _favoriteIds.asStateFlow()

    init {
        loadProducts()
        loadCategories()
        observeFavorites()
    }

    private fun loadProducts() {
        viewModelScope.launch {
            _products.value = Result.Loading
            try {
                val productList = productRepository.getProducts()
                _products.value = Result.Success(productList)
            } catch (e: Exception) {
                _products.value = Result.Error(e.message ?: "Failed to load products")
            }
        }
    }

    private fun loadCategories() {
        viewModelScope.launch {
            try {
                val categoryList = productRepository.getCategories()
                _categories.value = listOf("All") + categoryList
            } catch (_: Exception) {
                // Keep default "All" category
            }
        }
    }

    private fun observeFavorites() {
        viewModelScope.launch {
            favoriteRepository.getFavorites().collect { ids ->
                _favoriteIds.value = ids.toSet()
            }
        }
    }

    fun selectCategory(category: String) {
        _selectedCategory.value = category
        viewModelScope.launch {
            _products.value = Result.Loading
            try {
                val productList = if (category == "All") {
                    productRepository.getProducts()
                } else {
                    productRepository.getProductsByCategory(category)
                }
                _products.value = Result.Success(productList)
            } catch (e: Exception) {
                _products.value = Result.Error(e.message ?: "Failed to load products")
            }
        }
    }

    fun refreshProducts() {
        viewModelScope.launch {
            _products.value = Result.Loading
            try {
                val category = _selectedCategory.value
                val productList = if (category == "All") {
                    productRepository.getProducts(forceRefresh = true)
                } else {
                    productRepository.getProductsByCategory(category)
                }
                _products.value = Result.Success(productList)
            } catch (e: Exception) {
                _products.value = Result.Error(e.message ?: "Failed to refresh products")
            }
        }
    }

    fun toggleFavorite(productId: Int) {
        viewModelScope.launch {
            val currentFavorites = _favoriteIds.value
            if (currentFavorites.contains(productId)) {
                favoriteRepository.removeFavorite(productId)
            } else {
                favoriteRepository.addFavorite(productId)
            }
        }
    }
}
