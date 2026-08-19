package com.fakestore.app.ui.screens.ai.components

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.fakestore.app.data.remote.ai.ToolCall
import com.fakestore.app.data.remote.ai.ToolStatus

@Composable
fun ToolStatusChip(
    toolCall: ToolCall,
    modifier: Modifier = Modifier
) {
    val label = when (toolCall.name) {
        "search_products" -> "Searching products"
        "get_product_details" -> "Looking up product"
        "get_categories" -> "Fetching categories"
        "add_to_cart" -> "Adding to cart"
        "view_cart" -> "Checking cart"
        "get_favorites" -> "Loading favorites"
        else -> toolCall.name
    }

    val statusText = when (toolCall.status) {
        ToolStatus.PENDING, ToolStatus.RUNNING -> "$label..."
        ToolStatus.COMPLETED -> "$label — done"
        ToolStatus.FAILED -> "$label — failed"
    }

    val isRunning = toolCall.status == ToolStatus.RUNNING || toolCall.status == ToolStatus.PENDING

    Surface(
        shape = MaterialTheme.shapes.small,
        color = MaterialTheme.colorScheme.secondaryContainer,
        modifier = modifier
            .padding(bottom = 4.dp)
            .testTag("tool_status_chip")
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
        ) {
            if (isRunning) {
                CircularProgressIndicator(
                    modifier = Modifier.size(14.dp),
                    strokeWidth = 2.dp,
                    color = MaterialTheme.colorScheme.onSecondaryContainer
                )
            } else {
                Text(
                    text = if (toolCall.status == ToolStatus.COMPLETED) "✓" else "✗",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSecondaryContainer
                )
            }
            Spacer(Modifier.width(6.dp))
            Text(
                text = statusText,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSecondaryContainer
            )
        }
    }
}
