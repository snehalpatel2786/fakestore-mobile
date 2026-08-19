package com.fakestore.app.di

import com.fakestore.app.data.repository.AIRepository
import com.fakestore.app.data.repository.IAIRepository
import dagger.Binds
import dagger.Module
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
abstract class AIModule {

    @Binds
    @Singleton
    abstract fun bindAIRepository(impl: AIRepository): IAIRepository
}
