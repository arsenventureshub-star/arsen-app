package com.arsen.app.crypto

import android.content.Context
import android.util.Base64
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

object CryptoUtils {
    private const val PREFS = "fantansia_prefs"
    private const val KEY_FIELD = "symmetric_key"
    private const val AES = "AES"
    private const val TRANSFORMATION = "AES/GCM/NoPadding"

    fun generateOrGetKey(context: Context): ByteArray {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val existing = prefs.getString(KEY_FIELD, null)
        if (existing != null) return Base64.decode(existing, Base64.DEFAULT)

        val keyGen = KeyGenerator.getInstance(AES)
        keyGen.init(256)
        val key = keyGen.generateKey()
        val encoded = key.encoded
        prefs.edit().putString(KEY_FIELD, Base64.encodeToString(encoded, Base64.DEFAULT)).apply()
        return encoded
    }

    fun encrypt(plain: String, keyBytes: ByteArray): Pair<String, String> {
        val secretKey: SecretKey = SecretKeySpec(keyBytes, AES)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        val iv = ByteArray(12)
        SecureRandom().nextBytes(iv)
        val spec = GCMParameterSpec(128, iv)
        cipher.init(Cipher.ENCRYPT_MODE, secretKey, spec)
        val cipherBytes = cipher.doFinal(plain.toByteArray(Charsets.UTF_8))
        val cipherB64 = Base64.encodeToString(cipherBytes, Base64.NO_WRAP)
        val ivB64 = Base64.encodeToString(iv, Base64.NO_WRAP)
        return Pair(cipherB64, ivB64)
    }

    fun decrypt(cipherB64: String, ivB64: String, keyBytes: ByteArray): String {
        val secretKey: SecretKey = SecretKeySpec(keyBytes, AES)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        val iv = Base64.decode(ivB64, Base64.NO_WRAP)
        val spec = GCMParameterSpec(128, iv)
        cipher.init(Cipher.DECRYPT_MODE, secretKey, spec)
        val cipherBytes = Base64.decode(cipherB64, Base64.NO_WRAP)
        val plain = cipher.doFinal(cipherBytes)
        return String(plain, Charsets.UTF_8)
    }
}
