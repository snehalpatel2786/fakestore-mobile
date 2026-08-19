package com.fakestore.app.data.repository

import com.fakestore.app.data.local.dao.FavoriteDao
import com.fakestore.app.data.local.entity.FavoriteEntity
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class FavoriteRepository @Inject constructor(
    private val favoriteDao: FavoriteDao
) : IFavoriteRepository {

    override fun getFavorites(): Flow<List<Int>> {
        return favoriteDao.getAll().map { entities ->
            entities.map { it.productId }
        }
    }

    override fun isFavorite(productId: Int): Flow<Boolean> {
        return favoriteDao.isFavorite(productId)
    }

    override suspend fun toggleFavorite(productId: Int) {
        val currentlyFavorite = favoriteDao.isFavorite(productId).first()
        if (currentlyFavorite) {
            favoriteDao.delete(productId)
        } else {
            favoriteDao.insert(FavoriteEntity(productId = productId))
        }
    }

    override suspend fun addFavorite(productId: Int) {
        favoriteDao.insert(FavoriteEntity(productId = productId))
    }

    override suspend fun removeFavorite(productId: Int) {
        favoriteDao.delete(productId)
    }
}
