package com.fakestore.app.data.repository

import com.fakestore.app.data.remote.ai.ChatMessage
import kotlinx.coroutines.flow.StateFlow

interface IAIRepository {
    val messages: StateFlow<List<ChatMessage>>
    val isProcessing: StateFlow<Boolean>
    suspend fun sendMessage(content: String)
    fun clearConversation()
    fun updateApiKey(key: String)
    fun hasApiKey(): Boolean
}
