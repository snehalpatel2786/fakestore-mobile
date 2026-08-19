package com.fakestore.app.data.repository

import android.content.Context
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import com.fakestore.app.data.remote.ai.AIToolDefinitions
import com.fakestore.app.data.remote.ai.AIToolExecutor
import com.fakestore.app.data.remote.ai.ChatMessage
import com.fakestore.app.data.remote.ai.ClaudeApiService
import com.fakestore.app.data.remote.ai.ClaudeMessage
import com.fakestore.app.data.remote.ai.ClaudeRequest
import com.fakestore.app.data.remote.ai.ContentBlock
import com.fakestore.app.data.remote.ai.Role
import com.fakestore.app.data.remote.ai.ToolCall
import com.fakestore.app.data.remote.ai.ToolStatus
import com.fakestore.app.domain.model.Product
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AIRepository @Inject constructor(
    @ApplicationContext private val context: Context,
    private val claudeApiService: ClaudeApiService,
    private val toolExecutor: AIToolExecutor
) : IAIRepository {

    private val _messages = MutableStateFlow<List<ChatMessage>>(emptyList())
    override val messages: StateFlow<List<ChatMessage>> = _messages.asStateFlow()

    private val _isProcessing = MutableStateFlow(false)
    override val isProcessing: StateFlow<Boolean> = _isProcessing.asStateFlow()

    private val json = Json { ignoreUnknownKeys = true }

    private val conversationHistory = mutableListOf<ClaudeMessage>()

    private val encryptedPrefs by lazy {
        val masterKey = MasterKey.Builder(context)
            .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
            .build()
        EncryptedSharedPreferences.create(
            context,
            "ai_secure_prefs",
            masterKey,
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM
        )
    }

    companion object {
        private const val KEY_API_KEY = "claude_api_key"
        private const val SYSTEM_PROMPT = """You are a helpful shopping assistant for FakeStore, an e-commerce app. Help customers find products, compare items, get recommendations, and manage their shopping cart.

Guidelines:
- Be concise and helpful
- When showing products, mention key details (name, price, rating)
- Proactively suggest related products when relevant
- If a user seems undecided, offer comparisons
- Use tools to look up real product data rather than guessing
- When adding to cart, confirm the action was successful"""
    }

    override suspend fun sendMessage(content: String) {
        val apiKey = getApiKey() ?: return

        val userMessage = ChatMessage(role = Role.USER, content = content)
        _messages.value = _messages.value + userMessage
        _isProcessing.value = true

        conversationHistory.add(
            ClaudeMessage(
                role = "user",
                content = listOf(ContentBlock(type = "text", text = content))
            )
        )

        try {
            processConversationTurn(apiKey)
        } catch (e: Exception) {
            val errorMessage = ChatMessage(
                role = Role.ASSISTANT,
                content = "Sorry, something went wrong: ${e.message}"
            )
            _messages.value = _messages.value + errorMessage
        } finally {
            _isProcessing.value = false
        }
    }

    private suspend fun processConversationTurn(apiKey: String) {
        var streamedText = StringBuilder()
        var pendingToolCalls = mutableListOf<ToolCall>()
        var collectedProducts = mutableListOf<Product>()
        var streamingMessageId = ""

        val request = ClaudeRequest(
            system = SYSTEM_PROMPT,
            messages = conversationHistory.toList(),
            tools = AIToolDefinitions.tools
        )

        claudeApiService.sendMessage(
            apiKey = apiKey,
            request = request,
            onToken = { token ->
                streamedText.append(token)
                if (streamingMessageId.isEmpty()) {
                    val msg = ChatMessage(
                        role = Role.ASSISTANT,
                        content = streamedText.toString(),
                        isStreaming = true
                    )
                    streamingMessageId = msg.id
                    _messages.value = _messages.value + msg
                } else {
                    _messages.value = _messages.value.map {
                        if (it.id == streamingMessageId) it.copy(
                            content = streamedText.toString(),
                            isStreaming = true
                        ) else it
                    }
                }
            },
            onToolUse = { toolId, toolName, inputJson ->
                val toolCall = ToolCall(
                    id = toolId,
                    name = toolName,
                    input = try {
                        val parsed = json.decodeFromString<JsonObject>(inputJson)
                        parsed.mapValues { (_, v) -> v.toString().trim('"') }
                    } catch (_: Exception) {
                        emptyMap()
                    },
                    status = ToolStatus.RUNNING
                )
                pendingToolCalls.add(toolCall)

                if (streamingMessageId.isNotEmpty()) {
                    _messages.value = _messages.value.map {
                        if (it.id == streamingMessageId) it.copy(
                            toolCalls = pendingToolCalls.toList(),
                            isStreaming = true
                        ) else it
                    }
                } else {
                    val msg = ChatMessage(
                        role = Role.ASSISTANT,
                        content = streamedText.toString(),
                        toolCalls = pendingToolCalls.toList(),
                        isStreaming = true
                    )
                    streamingMessageId = msg.id
                    _messages.value = _messages.value + msg
                }
            },
            onComplete = {},
            onError = { error ->
                if (streamingMessageId.isNotEmpty()) {
                    _messages.value = _messages.value.map {
                        if (it.id == streamingMessageId) it.copy(
                            content = streamedText.toString().ifEmpty { "Sorry, an error occurred: $error" },
                            isStreaming = false
                        ) else it
                    }
                } else {
                    _messages.value = _messages.value + ChatMessage(
                        role = Role.ASSISTANT,
                        content = "Sorry, an error occurred: $error"
                    )
                }
            }
        )

        if (pendingToolCalls.isNotEmpty()) {
            val assistantContentBlocks = mutableListOf<ContentBlock>()
            if (streamedText.isNotEmpty()) {
                assistantContentBlocks.add(ContentBlock(type = "text", text = streamedText.toString()))
            }
            for (tc in pendingToolCalls) {
                val inputObj = try {
                    json.decodeFromString<JsonObject>(json.encodeToString(kotlinx.serialization.json.JsonObject.serializer(), buildInputObject(tc)))
                } catch (_: Exception) {
                    kotlinx.serialization.json.buildJsonObject {}
                }
                assistantContentBlocks.add(ContentBlock(type = "tool_use", id = tc.id, name = tc.name, input = inputObj))
            }
            conversationHistory.add(ClaudeMessage(role = "assistant", content = assistantContentBlocks))

            val toolResultBlocks = mutableListOf<ContentBlock>()
            val completedToolCalls = mutableListOf<ToolCall>()

            for (tc in pendingToolCalls) {
                val inputObj = try {
                    json.decodeFromString<JsonObject>(json.encodeToString(kotlinx.serialization.json.JsonObject.serializer(), buildInputObject(tc)))
                } catch (_: Exception) {
                    kotlinx.serialization.json.buildJsonObject {}
                }
                try {
                    val result = toolExecutor.execute(tc.name, inputObj)
                    collectedProducts.addAll(result.products)
                    completedToolCalls.add(tc.copy(result = result.json, status = ToolStatus.COMPLETED))
                    toolResultBlocks.add(ContentBlock(type = "tool_result", toolUseId = tc.id, content = result.json))
                } catch (e: Exception) {
                    completedToolCalls.add(tc.copy(result = e.message, status = ToolStatus.FAILED))
                    toolResultBlocks.add(ContentBlock(type = "tool_result", toolUseId = tc.id, content = """{"error": "${e.message}"}"""))
                }
            }

            if (streamingMessageId.isNotEmpty()) {
                _messages.value = _messages.value.map {
                    if (it.id == streamingMessageId) it.copy(
                        toolCalls = completedToolCalls,
                        isStreaming = true
                    ) else it
                }
            }

            conversationHistory.add(ClaudeMessage(role = "user", content = toolResultBlocks))

            val followupText = StringBuilder()
            var followupMessageId = ""

            val followupRequest = ClaudeRequest(
                system = SYSTEM_PROMPT,
                messages = conversationHistory.toList(),
                tools = AIToolDefinitions.tools
            )

            claudeApiService.sendMessage(
                apiKey = apiKey,
                request = followupRequest,
                onToken = { token ->
                    followupText.append(token)
                    if (streamingMessageId.isNotEmpty() && followupMessageId.isEmpty()) {
                        followupMessageId = streamingMessageId
                        _messages.value = _messages.value.map {
                            if (it.id == streamingMessageId) it.copy(
                                content = followupText.toString(),
                                toolCalls = completedToolCalls,
                                productCards = collectedProducts.toList().takeIf { p -> p.isNotEmpty() },
                                isStreaming = true
                            ) else it
                        }
                    } else if (followupMessageId.isNotEmpty()) {
                        _messages.value = _messages.value.map {
                            if (it.id == followupMessageId) it.copy(
                                content = followupText.toString(),
                                isStreaming = true
                            ) else it
                        }
                    }
                },
                onToolUse = { _, _, _ -> },
                onComplete = {
                    val finalId = followupMessageId.ifEmpty { streamingMessageId }
                    if (finalId.isNotEmpty()) {
                        _messages.value = _messages.value.map {
                            if (it.id == finalId) it.copy(
                                content = followupText.toString(),
                                toolCalls = completedToolCalls,
                                productCards = collectedProducts.toList().takeIf { p -> p.isNotEmpty() },
                                isStreaming = false
                            ) else it
                        }
                    }
                },
                onError = { error ->
                    val finalId = followupMessageId.ifEmpty { streamingMessageId }
                    if (finalId.isNotEmpty()) {
                        _messages.value = _messages.value.map {
                            if (it.id == finalId) it.copy(
                                content = followupText.toString().ifEmpty { "Error: $error" },
                                isStreaming = false
                            ) else it
                        }
                    }
                }
            )

            conversationHistory.add(
                ClaudeMessage(
                    role = "assistant",
                    content = listOf(ContentBlock(type = "text", text = followupText.toString()))
                )
            )
        } else {
            if (streamingMessageId.isNotEmpty()) {
                _messages.value = _messages.value.map {
                    if (it.id == streamingMessageId) it.copy(isStreaming = false) else it
                }
            }
            conversationHistory.add(
                ClaudeMessage(
                    role = "assistant",
                    content = listOf(ContentBlock(type = "text", text = streamedText.toString()))
                )
            )
        }
    }

    private fun buildInputObject(tc: ToolCall): JsonObject {
        return kotlinx.serialization.json.buildJsonObject {
            tc.input.forEach { (key, value) ->
                when (value) {
                    is Number -> put(key, kotlinx.serialization.json.JsonPrimitive(value))
                    is Boolean -> put(key, kotlinx.serialization.json.JsonPrimitive(value))
                    else -> put(key, kotlinx.serialization.json.JsonPrimitive(value.toString()))
                }
            }
        }
    }

    override fun clearConversation() {
        _messages.value = emptyList()
        conversationHistory.clear()
    }

    override fun updateApiKey(key: String) {
        encryptedPrefs.edit().putString(KEY_API_KEY, key).apply()
    }

    override fun hasApiKey(): Boolean {
        return getApiKey()?.isNotBlank() == true
    }

    private fun getApiKey(): String? {
        return encryptedPrefs.getString(KEY_API_KEY, null)
    }
}
