package com.fakestore.app.ui.screens.search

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
class SearchViewModel @Inject constructor(
    private val productRepository: IProductRepository,
    private val favoriteRepository: IFavoriteRepository
) : ViewModel() {

    private var allProducts: List<Product> = emptyList()

    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery.asStateFlow()

    private val _searchResults = MutableStateFlow<List<Product>>(emptyList())
    val searchResults: StateFlow<List<Product>> = _searchResults.asStateFlow()

    private val _categories = MutableStateFlow<List<String>>(emptyList())
    val categories: StateFlow<List<String>> = _categories.asStateFlow()

    private val _selectedCategory = MutableStateFlow<String?>(null)
    val selectedCategory: StateFlow<String?> = _selectedCategory.asStateFlow()

    private val _favoriteIds = MutableStateFlow<Set<Int>>(emptySet())
    val favoriteIds: StateFlow<Set<Int>> = _favoriteIds.asStateFlow()

    init {
        loadProducts()
        loadCategories()
        observeFavorites()
    }

    private fun loadProducts() {
        viewModelScope.launch {
            try {
                allProducts = productRepository.getProducts()
                filterProducts()
            } catch (_: Exception) {
                // Products failed to load
            }
        }
    }

    private fun loadCategories() {
        viewModelScope.launch {
            try {
                _categories.value = productRepository.getCategories()
            } catch (_: Exception) {
                // Categories failed to load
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

    fun onSearchQueryChange(query: String) {
        _searchQuery.value = query
        filterProducts()
    }

    fun selectCategory(category: String?) {
        _selectedCategory.value = category
        filterProducts()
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

    private fun filterProducts() {
        val query = _searchQuery.value
        val category = _selectedCategory.value

        _searchResults.value = allProducts.filter { product ->
            val matchesQuery = query.isBlank() ||
                product.title.contains(query, ignoreCase = true)
            val matchesCategory = category == null ||
                product.category.equals(category, ignoreCase = true)
            matchesQuery && matchesCategory
        }
    }
}
