package com.arsen.app.data

data class Match(
    val id: String = "",
    val userA: String = "",
    val userB: String = "",
    val createdAt: Long = System.currentTimeMillis(),
    val status: String = "matched" // matched, blocked, reported
)
