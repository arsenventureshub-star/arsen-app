package com.arsen.app.auth

import android.content.Context
import com.arsen.app.backend.BackendApi
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.UUID

object AuthManager {
    private const val PREFS = "fantansia_session"
    private const val KEY_USER_ID = "user_id"
    private const val KEY_EMAIL = "email"
    private const val KEY_DISPLAY_NAME = "display_name"
    private const val KEY_TOKEN = "token"
    private const val KEY_IS_GUEST = "is_guest"

    fun isSignedIn(context: Context): Boolean {
        return getUserId(context).isNotEmpty()
    }

    fun getCurrentUser(context: Context): UserSession? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val uid = prefs.getString(KEY_USER_ID, "") ?: ""
        if (uid.isEmpty()) return null

        return UserSession(
            uid = uid,
            email = prefs.getString(KEY_EMAIL, "") ?: "",
            displayName = prefs.getString(KEY_DISPLAY_NAME, "") ?: "",
            token = prefs.getString(KEY_TOKEN, "") ?: "",
            isGuest = prefs.getBoolean(KEY_IS_GUEST, false)
        )
    }

    suspend fun loginWithEmail(context: Context, email: String, password: String): Result<UserSession> {
        return withContext(Dispatchers.IO) {
            val normalizedEmail = email.trim().lowercase()
            if (normalizedEmail.isEmpty() || password.isEmpty()) {
                return@withContext Result.failure(IllegalArgumentException("Email and password are required."))
            }

            val response = BackendApi.login(context, normalizedEmail, password)
                ?: return@withContext Result.failure(IllegalStateException("Login request failed"))

            if (response.optString("error").isNotEmpty()) {
                return@withContext Result.failure(IllegalStateException(response.optString("error")))
            }

            val token = response.optString("token")
            val userJson = response.optJSONObject("user")
                ?: return@withContext Result.failure(IllegalStateException("Invalid login response"))

            val uid = userJson.optString("id")
            val displayName = userJson.optString("displayName", userJson.optString("email", "Member").substringBefore('@'))
            val session = UserSession(
                uid = uid,
                email = normalizedEmail,
                displayName = displayName,
                token = token,
                isGuest = false
            )
            saveSession(context, session)
            Result.success(session)
        }
    }

    fun loginAsGuest(context: Context): UserSession {
        val uid = "guest_${UUID.randomUUID()}"
        val session = UserSession(uid = uid, email = "", displayName = "Guest", token = UUID.randomUUID().toString(), isGuest = true)
        saveSession(context, session)
        return session
    }

    fun logout(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit().clear().apply()
    }

    private fun saveSession(context: Context, session: UserSession) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(KEY_USER_ID, session.uid)
            .putString(KEY_EMAIL, session.email)
            .putString(KEY_DISPLAY_NAME, session.displayName)
            .putString(KEY_TOKEN, session.token)
            .putBoolean(KEY_IS_GUEST, session.isGuest)
            .apply()
    }

    private fun getUserId(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return prefs.getString(KEY_USER_ID, "") ?: ""
    }
}
