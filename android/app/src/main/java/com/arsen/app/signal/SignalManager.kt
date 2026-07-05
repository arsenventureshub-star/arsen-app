package com.arsen.app.signal

import android.content.Context
import com.arsen.app.auth.AuthManager

object SignalManager {
    fun generateAndUploadPrekeys(context: Context) {
        val user = AuthManager.getCurrentUser(context) ?: return
        SignalSessionManager.initialize(context)
        SignalSessionManager.uploadLocalPrekeys(user.uid)
    }
}
