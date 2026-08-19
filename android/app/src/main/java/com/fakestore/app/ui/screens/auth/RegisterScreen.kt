package com.fakestore.app.ui.screens.auth

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import com.fakestore.app.util.Result

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RegisterScreen(
    onRegisterSuccess: () -> Unit,
    onBackClick: () -> Unit,
    viewModel: AuthViewModel = hiltViewModel()
) {
    val registerFirstname by viewModel.registerFirstname.collectAsState()
    val registerLastname by viewModel.registerLastname.collectAsState()
    val registerEmail by viewModel.registerEmail.collectAsState()
    val registerUsername by viewModel.registerUsername.collectAsState()
    val registerPassword by viewModel.registerPassword.collectAsState()
    val registerPhone by viewModel.registerPhone.collectAsState()
    val registerResult by viewModel.registerResult.collectAsState()
    val scrollState = rememberScrollState()

    LaunchedEffect(registerResult) {
        if (registerResult is Result.Success) {
            viewModel.clearRegisterResult()
            onRegisterSuccess()
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Create Account") },
                navigationIcon = {
                    IconButton(
                        onClick = onBackClick,
                        modifier = Modifier
                            .testTag("register_back_button")
                            .semantics { contentDescription = "Go back" }
                    ) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = "Go back"
                        )
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.surface
                )
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .padding(horizontal = 24.dp)
                .verticalScroll(scrollState),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Spacer(modifier = Modifier.height(16.dp))

            OutlinedTextField(
                value = registerFirstname,
                onValueChange = { viewModel.updateRegisterFirstname(it) },
                label = { Text("First name") },
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_firstname_field")
                    .semantics { contentDescription = "First name" }
            )

            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = registerLastname,
                onValueChange = { viewModel.updateRegisterLastname(it) },
                label = { Text("Last name") },
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_lastname_field")
                    .semantics { contentDescription = "Last name" }
            )

            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = registerEmail,
                onValueChange = { viewModel.updateRegisterEmail(it) },
                label = { Text("Email") },
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_email_field")
                    .semantics { contentDescription = "Email" }
            )

            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = registerUsername,
                onValueChange = { viewModel.updateRegisterUsername(it) },
                label = { Text("Username") },
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_username_field")
                    .semantics { contentDescription = "Username" }
            )

            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = registerPassword,
                onValueChange = { viewModel.updateRegisterPassword(it) },
                label = { Text("Password") },
                singleLine = true,
                visualTransformation = PasswordVisualTransformation(),
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_password_field")
                    .semantics { contentDescription = "Password" }
            )

            Spacer(modifier = Modifier.height(12.dp))

            OutlinedTextField(
                value = registerPhone,
                onValueChange = { viewModel.updateRegisterPhone(it) },
                label = { Text("Phone number") },
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("register_phone_field")
                    .semantics { contentDescription = "Phone number" }
            )

            Spacer(modifier = Modifier.height(8.dp))

            if (registerResult is Result.Error) {
                Text(
                    text = (registerResult as Result.Error).message,
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier
                        .testTag("register_error_message")
                        .semantics { contentDescription = "Registration error" }
                )
                Spacer(modifier = Modifier.height(8.dp))
            }

            Button(
                onClick = { viewModel.register() },
                enabled = registerResult !is Result.Loading,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(48.dp)
                    .testTag("register_button")
                    .semantics { contentDescription = "Create account" }
            ) {
                if (registerResult is Result.Loading) {
                    CircularProgressIndicator(
                        modifier = Modifier
                            .size(24.dp)
                            .testTag("register_loading_indicator"),
                        color = MaterialTheme.colorScheme.onPrimary,
                        strokeWidth = 2.dp
                    )
                } else {
                    Text("Create Account")
                }
            }

            Spacer(modifier = Modifier.height(24.dp))
        }
    }
}
