package com.arsen.app.data

data class Report(
    val id: String = "",
    val reporterUid: String = "",
    val reportedUid: String = "",
    val reason: String = "",
    val evidence: List<String> = emptyList(),
    val createdAt: Long = System.currentTimeMillis()
)
