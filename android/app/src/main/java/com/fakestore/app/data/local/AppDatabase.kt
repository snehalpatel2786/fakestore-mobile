package com.fakestore.app.data.local

import androidx.room.Database
import androidx.room.RoomDatabase
import com.fakestore.app.data.local.dao.FavoriteDao
import com.fakestore.app.data.local.dao.OrderDao
import com.fakestore.app.data.local.entity.FavoriteEntity
import com.fakestore.app.data.local.entity.OrderEntity

@Database(
    entities = [FavoriteEntity::class, OrderEntity::class],
    version = 1,
    exportSchema = false
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun favoriteDao(): FavoriteDao
    abstract fun orderDao(): OrderDao
}
