package com.arsen.app.auth

data class UserSession(
    val uid: String = "",
    val email: String = "",
    val displayName: String = "",
    val token: String = "",
    val isGuest: Boolean = false
)
