package com.fakestore.app.ui.screens.checkout

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CheckoutScreen(
    onOrderPlaced: () -> Unit,
    onBackClick: () -> Unit,
    viewModel: CheckoutViewModel = hiltViewModel()
) {
    val street by viewModel.street.collectAsState()
    val city by viewModel.city.collectAsState()
    val zip by viewModel.zip.collectAsState()
    val phone by viewModel.phone.collectAsState()
    val cashOnDelivery by viewModel.cashOnDelivery.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val orderPlaced by viewModel.orderPlaced.collectAsState()
    val cartItems by viewModel.cartItems.collectAsState()

    if (orderPlaced) {
        AlertDialog(
            onDismissRequest = { },
            title = {
                Text(
                    text = "Order Placed!",
                    modifier = Modifier.testTag("checkout_success_title")
                )
            },
            text = {
                Text(
                    text = "Your order has been placed successfully",
                    modifier = Modifier.testTag("checkout_success_message")
                )
            },
            confirmButton = {
                TextButton(
                    onClick = onOrderPlaced,
                    modifier = Modifier
                        .testTag("checkout_success_view_orders_button")
                        .semantics { contentDescription = "View orders" }
                ) {
                    Text(text = "View Orders")
                }
            },
            modifier = Modifier.testTag("checkout_success_dialog")
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = "Checkout",
                        modifier = Modifier.testTag("checkout_title")
                    )
                },
                navigationIcon = {
                    IconButton(
                        onClick = onBackClick,
                        modifier = Modifier
                            .testTag("checkout_back_button")
                            .semantics { contentDescription = "Go back" }
                    ) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = null
                        )
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primary,
                    titleContentColor = MaterialTheme.colorScheme.onPrimary,
                    navigationIconContentColor = MaterialTheme.colorScheme.onPrimary
                )
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
        ) {
            // Order Summary Section
            Text(
                text = "Order Summary",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.testTag("checkout_order_summary_label")
            )
            Spacer(modifier = Modifier.height(8.dp))

            cartItems.forEach { cartItem ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 4.dp)
                        .testTag("checkout_item_${cartItem.product.id}"),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = cartItem.product.title,
                        style = MaterialTheme.typography.bodyMedium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.weight(1f)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "x${cartItem.quantity}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "$%.2f".format(cartItem.product.price * cartItem.quantity),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Medium
                    )
                }
            }

            Spacer(modifier = Modifier.height(8.dp))
            HorizontalDivider()
            Spacer(modifier = Modifier.height(8.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Total",
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.weight(1f)
                )
                Text(
                    text = "$%.2f".format(viewModel.totalAmount),
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.testTag("checkout_total")
                )
            }

            Spacer(modifier = Modifier.height(24.dp))

            // Shipping Address Section
            Text(
                text = "Shipping Address",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.testTag("checkout_shipping_label")
            )
            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = street,
                onValueChange = { viewModel.updateStreet(it) },
                label = { Text("Street Address") },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("checkout_address_street")
                    .semantics { contentDescription = "Street address" },
                singleLine = true
            )
            Spacer(modifier = Modifier.height(8.dp))

            OutlinedTextField(
                value = city,
                onValueChange = { viewModel.updateCity(it) },
                label = { Text("City") },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("checkout_address_city")
                    .semantics { contentDescription = "City" },
                singleLine = true
            )
            Spacer(modifier = Modifier.height(8.dp))

            OutlinedTextField(
                value = zip,
                onValueChange = { viewModel.updateZip(it) },
                label = { Text("ZIP Code") },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("checkout_address_zip")
                    .semantics { contentDescription = "ZIP code" },
                singleLine = true
            )
            Spacer(modifier = Modifier.height(8.dp))

            OutlinedTextField(
                value = phone,
                onValueChange = { viewModel.updatePhone(it) },
                label = { Text("Phone Number") },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("checkout_phone")
                    .semantics { contentDescription = "Phone number" },
                singleLine = true
            )

            Spacer(modifier = Modifier.height(24.dp))

            // Payment Method Section
            Text(
                text = "Payment Method",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.testTag("checkout_payment_label")
            )
            Spacer(modifier = Modifier.height(12.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Cash on Delivery",
                    style = MaterialTheme.typography.bodyLarge,
                    modifier = Modifier.weight(1f)
                )
                Switch(
                    checked = cashOnDelivery,
                    onCheckedChange = { viewModel.togglePaymentMethod() },
                    modifier = Modifier
                        .testTag("checkout_payment_switch")
                        .semantics { contentDescription = "Cash on delivery" }
                )
            }

            Spacer(modifier = Modifier.height(32.dp))

            Button(
                onClick = { viewModel.placeOrder() },
                enabled = viewModel.isFormValid() && !isLoading,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(56.dp)
                    .testTag("checkout_place_order_button")
                    .semantics { contentDescription = "Place order" }
            ) {
                if (isLoading) {
                    CircularProgressIndicator(
                        color = MaterialTheme.colorScheme.onPrimary,
                        modifier = Modifier
                            .testTag("checkout_loading")
                            .semantics { contentDescription = "Placing order" }
                    )
                } else {
                    Text(
                        text = "Place Order",
                        style = MaterialTheme.typography.titleMedium
                    )
                }
            }
        }
    }
}
