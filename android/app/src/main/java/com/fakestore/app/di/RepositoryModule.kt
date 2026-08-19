package com.fakestore.app.di

import com.fakestore.app.data.repository.AuthRepository
import com.fakestore.app.data.repository.CartRepository
import com.fakestore.app.data.repository.FavoriteRepository
import com.fakestore.app.data.repository.IAuthRepository
import com.fakestore.app.data.repository.ICartRepository
import com.fakestore.app.data.repository.IFavoriteRepository
import com.fakestore.app.data.repository.IOrderRepository
import com.fakestore.app.data.repository.IProductRepository
import com.fakestore.app.data.repository.OrderRepository
import com.fakestore.app.data.repository.ProductRepository
import dagger.Binds
import dagger.Module
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
abstract class RepositoryModule {

    @Binds
    @Singleton
    abstract fun bindProductRepository(impl: ProductRepository): IProductRepository

    @Binds
    @Singleton
    abstract fun bindCartRepository(impl: CartRepository): ICartRepository

    @Binds
    @Singleton
    abstract fun bindAuthRepository(impl: AuthRepository): IAuthRepository

    @Binds
    @Singleton
    abstract fun bindFavoriteRepository(impl: FavoriteRepository): IFavoriteRepository

    @Binds
    @Singleton
    abstract fun bindOrderRepository(impl: OrderRepository): IOrderRepository
}
