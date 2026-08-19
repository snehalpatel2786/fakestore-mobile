package com.fakestore.app.data.remote.dto

import com.fakestore.app.domain.model.User
import kotlinx.serialization.Serializable

@Serializable
data class NameDto(
    val firstname: String,
    val lastname: String
)

@Serializable
data class GeoDto(
    val lat: String,
    val long: String
)

@Serializable
data class AddressDto(
    val city: String,
    val street: String,
    val number: Int,
    val zipcode: String,
    val geolocation: GeoDto
)

@Serializable
data class UserDto(
    val id: Int,
    val email: String,
    val username: String,
    val password: String,
    val name: NameDto,
    val address: AddressDto,
    val phone: String
) {
    fun toDomain(): User = User(
        id = id,
        email = email,
        username = username,
        firstName = name.firstname,
        lastName = name.lastname,
        phone = phone
    )
}
