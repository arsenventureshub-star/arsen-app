package com.arsen.app.signal

import android.content.Context

/**
 * Stub implementation of Signal key storage.
 * End-to-end encryption is not yet enabled.
 * TODO: Re-implement with a compatible Signal library version.
 */
object SignalKeyStore {

    fun getOrCreateIdentityKeyPair(context: Context): Any {
        // Stub: Return a dummy object
        return Any()
    }

    fun getRegistrationId(context: Context): Int {
        // Stub: Return a dummy registration ID
        return 12345
    }
}
