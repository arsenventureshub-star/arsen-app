package com.arsen.app.signal

import android.content.Context
import android.util.Base64

/**
 * Stub implementation of Signal protocol session manager.
 * End-to-end encryption is not yet enabled.
 * TODO: Re-implement with a compatible Signal library version.
 */
object SignalSessionManager {

    fun initialize(context: Context) {
        // Stub: No-op
    }

    fun uploadLocalPrekeys(userUid: String) {
        // Stub: No-op
    }

    suspend fun encryptMessage(context: Context, recipientUid: String, plainText: String): String {
        // Stub: Return base64 of plain text (not encrypted)
        return Base64.encodeToString(plainText.toByteArray(Charsets.UTF_8), Base64.NO_WRAP)
    }

    fun decryptMessage(context: Context, senderUid: String, serializedBase64: String): String {
        // Stub: Decode from base64 (not actually decrypted)
        return try {
            String(Base64.decode(serializedBase64, Base64.NO_WRAP), Charsets.UTF_8)
        } catch (e: Exception) {
            "[unable to decrypt]"
        }
    }
}
