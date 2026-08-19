package com.fakestore.app.ui.screens.ai

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fakestore.app.data.remote.ai.ChatMessage
import com.fakestore.app.data.repository.IAIRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AskAIViewModel @Inject constructor(
    private val aiRepository: IAIRepository
) : ViewModel() {

    val messages: StateFlow<List<ChatMessage>> = aiRepository.messages
    val isProcessing: StateFlow<Boolean> = aiRepository.isProcessing

    private val _hasApiKey = MutableStateFlow(aiRepository.hasApiKey())
    val hasApiKey: StateFlow<Boolean> = _hasApiKey.asStateFlow()

    fun sendMessage(text: String) {
        if (text.isBlank() || isProcessing.value) return
        viewModelScope.launch {
            aiRepository.sendMessage(text)
        }
    }

    fun clearChat() {
        aiRepository.clearConversation()
    }

    fun setApiKey(key: String) {
        aiRepository.updateApiKey(key)
        _hasApiKey.value = key.isNotBlank()
    }
}
