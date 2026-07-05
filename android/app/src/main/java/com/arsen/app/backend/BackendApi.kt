package com.arsen.app.backend

import android.content.Context
import com.arsen.app.auth.AuthManager
import com.arsen.app.data.Match
import com.arsen.app.data.Message
import com.arsen.app.data.Report
import com.arsen.app.data.User
import com.arsen.app.BuildConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject

object BackendApi {
    private val BASE_URL = BuildConfig.BACKEND_BASE_URL

    private val JSON_MEDIA_TYPE = "application/json; charset=utf-8".toMediaTypeOrNull()
    private val httpClient = OkHttpClient()

    private fun bearerToken(context: Context): String? {
        return AuthManager.getCurrentUser(context)?.token?.takeIf { it.isNotEmpty() }
    }

    private fun addAuthorization(requestBuilder: Request.Builder, context: Context) {
        bearerToken(context)?.let { token ->
            requestBuilder.addHeader("Authorization", "Bearer $token")
        }
    }

    suspend fun login(context: Context, email: String, password: String): JSONObject? {
        return withContext(Dispatchers.IO) {
            val payload = JSONObject().apply {
                put("email", email.trim().lowercase())
                put("password", password)
            }
            postJson(context, "auth/login", payload)
        }
    }

    suspend fun saveUserProfile(context: Context, user: User) {
        withContext(Dispatchers.IO) {
            val payload = JSONObject().apply {
                put("id", user.uid)
                put("displayName", user.displayName)
                put("email", user.email)
                put("phoneNumber", user.phoneNumber)
                put("birthdate", "")
                put("bio", user.bio)
                put("gender", user.gender)
                put("pictureUrls", JSONArray())
                put("status", "active")
                put("createdAt", System.currentTimeMillis().toString())
            }

            val updated = putJson(context, "users/${user.uid}", payload)
            if (updated == null || updated.has("error")) {
                postJson(context, "users", payload)
            }
        }
    }

    suspend fun fetchUserProfile(context: Context, uid: String): User? {
        return withContext(Dispatchers.IO) {
            val response = getJson(context, "users/$uid") ?: return@withContext null
            parseUser(response)
        }
    }

    suspend fun fetchMatches(context: Context, currentUid: String?): List<User> {
        return withContext(Dispatchers.IO) {
            val response = getJsonArray(context, "users") ?: return@withContext emptyList()
            val users = mutableListOf<User>()
            for (i in 0 until response.length()) {
                val item = response.getJSONObject(i)
                val uid = item.optString("id", item.optString("uid", ""))
                if (uid.isEmpty() || uid == currentUid) continue
                users.add(parseUser(item))
            }
            users
        }
    }

    suspend fun createMatch(context: Context, match: Match) {
        withContext(Dispatchers.IO) {
            val payload = JSONObject().apply {
                put("id", match.id)
                put("userA", match.userA)
                put("userB", match.userB)
                put("status", match.status)
                put("createdAt", match.createdAt.toString())
            }
            postJson(context, "matches", payload)
        }
    }

    suspend fun fetchChatMessages(context: Context, chatId: String): List<Message> {
        return withContext(Dispatchers.IO) {
            val response = getJsonArray(context, "chats/$chatId/messages") ?: return@withContext emptyList()
            val messages = mutableListOf<Message>()
            for (i in 0 until response.length()) {
                val item = response.getJSONObject(i)
                messages.add(
                    Message(
                        id = item.optString("id", ""),
                        fromUid = item.optString("fromUser", ""),
                        toUid = item.optString("toUser", ""),
                        serializedMessage = item.optString("payload", ""),
                        timestamp = item.optLong("createdAt", System.currentTimeMillis()),
                        encrypted = item.optJSONObject("metadata")?.optBoolean("encrypted", true) ?: true
                    )
                )
            }
            messages.sortedBy { it.timestamp }
        }
    }

    suspend fun sendChatMessage(context: Context, chatId: String, message: Message) {
        withContext(Dispatchers.IO) {
            val payload = JSONObject().apply {
                put("fromUser", message.fromUid)
                put("toUser", message.toUid)
                put("payload", message.serializedMessage)
                put("metadata", JSONObject().apply { put("encrypted", message.encrypted) })
            }
            postJson(context, "chats/$chatId/messages", payload)
        }
    }

    suspend fun submitReport(context: Context, report: Report) {
        withContext(Dispatchers.IO) {
            val payload = JSONObject().apply {
                put("reporterUserId", report.reporterUid)
                put("reportedUserId", report.reportedUid)
                put("reason", report.reason)
                put("evidenceUrls", JSONArray())
                put("createdAt", report.createdAt.toString())
            }
            postJson(context, "reports", payload)
        }
    }

    private fun parseUser(item: JSONObject): User {
        return User(
            uid = item.optString("id", item.optString("uid", "")),
            email = item.optString("email", ""),
            displayName = item.optString("displayName", ""),
            age = item.optInt("age", 0),
            bio = item.optString("bio", ""),
            gender = item.optString("gender", ""),
            phoneNumber = item.optString("phoneNumber", ""),
            createdAt = item.optLong("createdAt", System.currentTimeMillis())
        )
    }

    private fun getJson(context: Context, path: String): JSONObject? {
        return try {
            val requestBuilder = Request.Builder().url("$BASE_URL/$path").get()
            addAuthorization(requestBuilder, context)
            val response = httpClient.newCall(requestBuilder.build()).execute()
            if (!response.isSuccessful) return null
            val responseBody = response.body?.string() ?: return null
            JSONObject(responseBody)
        } catch (_: Exception) {
            null
        }
    }

    private fun getJsonArray(context: Context, path: String): JSONArray? {
        return try {
            val requestBuilder = Request.Builder().url("$BASE_URL/$path").get()
            addAuthorization(requestBuilder, context)
            val response = httpClient.newCall(requestBuilder.build()).execute()
            if (!response.isSuccessful) return null
            val responseBody = response.body?.string() ?: return null
            JSONArray(responseBody)
        } catch (_: Exception) {
            null
        }
    }

    private fun postJson(context: Context, path: String, payload: JSONObject): JSONObject? {
        return requestJson(context, "POST", path, payload)
    }

    private fun putJson(context: Context, path: String, payload: JSONObject): JSONObject? {
        return requestJson(context, "PUT", path, payload)
    }

    private fun requestJson(context: Context, method: String, path: String, payload: JSONObject?): JSONObject? {
        return try {
            val requestBuilder = Request.Builder().url("$BASE_URL/$path")
            addAuthorization(requestBuilder, context)
            val requestBody = payload?.toString()?.toRequestBody(JSON_MEDIA_TYPE)
            val request = requestBuilder.method(method, requestBody).build()
            val response = httpClient.newCall(request).execute()
            if (!response.isSuccessful) return null
            val responseBody = response.body?.string() ?: return null
            JSONObject(responseBody)
        } catch (_: Exception) {
            null
        }
    }
}
