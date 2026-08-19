package com.fakestore.app.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "favorites")
data class FavoriteEntity(
    @PrimaryKey
    val productId: Int,
    val dateAdded: Long = System.currentTimeMillis()
)
