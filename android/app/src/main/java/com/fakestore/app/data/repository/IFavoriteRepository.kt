package com.fakestore.app.data.repository

import kotlinx.coroutines.flow.Flow

interface IFavoriteRepository {
    fun getFavorites(): Flow<List<Int>>
    fun isFavorite(productId: Int): Flow<Boolean>
    suspend fun toggleFavorite(productId: Int)
    suspend fun addFavorite(productId: Int)
    suspend fun removeFavorite(productId: Int)
}
