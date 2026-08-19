package com.fakestore.app.data.remote.ai

import android.util.Log
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.io.BufferedReader
import java.util.concurrent.TimeUnit
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ClaudeApiService @Inject constructor() {

    private val json = Json {
        ignoreUnknownKeys = true
        encodeDefaults = true
    }

    private val client = OkHttpClient.Builder()
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(60, TimeUnit.SECONDS)
        .writeTimeout(30, TimeUnit.SECONDS)
        .build()

    suspend fun sendMessage(
        apiKey: String,
        request: ClaudeRequest,
        onToken: (String) -> Unit,
        onToolUse: (String, String, String) -> Unit,
        onComplete: () -> Unit,
        onError: (String) -> Unit
    ) {
        val streamingRequest = request.copy(stream = true)
        val body = json.encodeToString(streamingRequest)

        val httpRequest = Request.Builder()
            .url("https://api.anthropic.com/v1/messages")
            .addHeader("x-api-key", apiKey)
            .addHeader("anthropic-version", "2023-06-01")
            .addHeader("content-type", "application/json")
            .post(body.toRequestBody("application/json".toMediaType()))
            .build()

        withContext(Dispatchers.IO) {
            var attempt = 0
            val maxAttempts = 3

            while (attempt < maxAttempts) {
                try {
                    val response = client.newCall(httpRequest).execute()
                    if (!response.isSuccessful) {
                        val errorBody = response.body?.string() ?: "Unknown error"
                        if (response.code in listOf(429, 500, 502, 503) && attempt < maxAttempts - 1) {
                            attempt++
                            val delayMs = 1000L * (1 shl attempt)
                            delay(delayMs)
                            continue
                        }
                        onError("API error ${response.code}: $errorBody")
                        return@withContext
                    }

                    val reader = response.body?.source()?.inputStream()?.bufferedReader()
                        ?: run {
                            onError("Empty response body")
                            return@withContext
                        }

                    processStream(reader, onToken, onToolUse, onComplete, onError)
                    return@withContext
                } catch (e: Exception) {
                    if (attempt < maxAttempts - 1) {
                        attempt++
                        val delayMs = 1000L * (1 shl attempt)
                        delay(delayMs)
                        continue
                    }
                    onError("Request failed: ${e.message}")
                    return@withContext
                }
            }
        }
    }

    suspend fun sendMessageSync(
        apiKey: String,
        request: ClaudeRequest
    ): ClaudeResponse {
        val nonStreamRequest = request.copy(stream = false)
        val body = json.encodeToString(nonStreamRequest)

        val httpRequest = Request.Builder()
            .url("https://api.anthropic.com/v1/messages")
            .addHeader("x-api-key", apiKey)
            .addHeader("anthropic-version", "2023-06-01")
            .addHeader("content-type", "application/json")
            .post(body.toRequestBody("application/json".toMediaType()))
            .build()

        return withContext(Dispatchers.IO) {
            val response = client.newCall(httpRequest).execute()
            val responseBody = response.body?.string() ?: throw Exception("Empty response")
            if (!response.isSuccessful) {
                throw Exception("API error ${response.code}: $responseBody")
            }
            json.decodeFromString<ClaudeResponse>(responseBody)
        }
    }

    private fun processStream(
        reader: BufferedReader,
        onToken: (String) -> Unit,
        onToolUse: (String, String, String) -> Unit,
        onComplete: () -> Unit,
        onError: (String) -> Unit
    ) {
        var currentToolId = ""
        var currentToolName = ""
        var toolInputJson = StringBuilder()
        var inToolInput = false

        try {
            reader.forEachLine { line ->
                if (!line.startsWith("data: ")) return@forEachLine
                val data = line.removePrefix("data: ").trim()
                if (data.isEmpty() || data == "[DONE]") return@forEachLine

                try {
                    val event = json.decodeFromString<StreamEvent>(data)
                    when (event.type) {
                        "content_block_start" -> {
                            if (event.contentBlock?.type == "tool_use") {
                                currentToolId = event.contentBlock.id ?: ""
                                currentToolName = event.contentBlock.name ?: ""
                                toolInputJson = StringBuilder()
                                inToolInput = true
                            }
                        }
                        "content_block_delta" -> {
                            val delta = event.delta ?: return@forEachLine
                            when (delta.type) {
                                "text_delta" -> delta.text?.let { onToken(it) }
                                "input_json_delta" -> {
                                    delta.partialJson?.let { toolInputJson.append(it) }
                                }
                            }
                        }
                        "content_block_stop" -> {
                            if (inToolInput) {
                                onToolUse(currentToolId, currentToolName, toolInputJson.toString())
                                inToolInput = false
                            }
                        }
                        "message_delta" -> {
                            if (event.delta?.stopReason == "end_turn") {
                                onComplete()
                            } else if (event.delta?.stopReason == "tool_use") {
                                // Tool use turn ended — caller handles the tool loop
                            }
                        }
                        "message_stop" -> onComplete()
                    }
                } catch (e: Exception) {
                    Log.w("ClaudeApiService", "Failed to parse SSE event: $data", e)
                }
            }
        } catch (e: Exception) {
            onError("Stream error: ${e.message}")
        }
    }
}
