package com.fakestore.app.data.remote.ai

import com.fakestore.app.domain.model.Product
import java.util.UUID

data class ChatMessage(
    val id: String = UUID.randomUUID().toString(),
    val role: Role,
    val content: String,
    val timestamp: Long = System.currentTimeMillis(),
    val toolCalls: List<ToolCall>? = null,
    val productCards: List<Product>? = null,
    val isStreaming: Boolean = false
)

enum class Role { USER, ASSISTANT, SYSTEM }

data class ToolCall(
    val id: String = "",
    val name: String,
    val input: Map<String, Any?> = emptyMap(),
    val result: String? = null,
    val status: ToolStatus = ToolStatus.PENDING
)

enum class ToolStatus { PENDING, RUNNING, COMPLETED, FAILED }
