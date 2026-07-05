package com.arsen.app.data

data class User(
    val uid: String = "",
    val email: String = "",
    val phoneNumber: String = "",
    val displayName: String = "",
    val age: Int = 0,
    val bio: String = "",
    val gender: String = "",
    val location: GeoPoint? = null,
    val createdAt: Long = System.currentTimeMillis()
)

data class GeoPoint(
    val lat: Double = 0.0,
    val lon: Double = 0.0
)
