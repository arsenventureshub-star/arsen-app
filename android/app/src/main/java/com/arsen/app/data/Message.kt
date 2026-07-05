
package com.arsen.app.data

data class Message(
    val id: String = "",
    val fromUid: String = "",
    val toUid: String = "",
    val serializedMessage: String = "",
    val timestamp: Long = System.currentTimeMillis(),
    val encrypted: Boolean = true
)
