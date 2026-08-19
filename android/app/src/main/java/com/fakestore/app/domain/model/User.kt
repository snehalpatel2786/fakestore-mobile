package com.fakestore.app.domain.model

data class User(
    val id: Int,
    val email: String,
    val username: String,
    val firstName: String,
    val lastName: String,
    val phone: String
)
