package com.arsen.app

import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.arsen.app.auth.AuthManager
import com.arsen.app.backend.BackendApi
import com.arsen.app.data.Message
import com.arsen.app.signal.SignalSessionManager
import kotlinx.coroutines.launch
import java.util.UUID

class ChatActivity : AppCompatActivity() {
    private lateinit var adapter: MessageAdapter
    private lateinit var chatId: String
    private lateinit var recipientUid: String
    private val currentUid get() = AuthManager.getCurrentUser(this)?.uid ?: ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_chat)

        val uid = currentUid
        if (uid.isEmpty()) {
            finish()
            return
        }

        SignalSessionManager.initialize(this)

        chatId = intent.getStringExtra("chatId") ?: "default_chat"
        recipientUid = intent.getStringExtra("recipientUid") ?: uid

        val rv = findViewById<RecyclerView>(R.id.rv_messages)
        rv.layoutManager = LinearLayoutManager(this)
        adapter = MessageAdapter(uid)
        rv.adapter = adapter

        val input = findViewById<EditText>(R.id.et_message)
        findViewById<Button>(R.id.btn_send).setOnClickListener {
            val text = input.text.toString().trim()
            if (text.isNotEmpty()) {
                lifecycleScope.launch {
                    sendMessage(text)
                    input.text.clear()
                }
            }
        }

        findViewById<Button>(R.id.btn_report).setOnClickListener {
            val intent = Intent(this, ReportActivity::class.java).apply {
                putExtra("reportedUid", recipientUid)
            }
            startActivity(intent)
        }

        loadMessages()
    }

    private fun loadMessages() {
        lifecycleScope.launch {
            val messages = BackendApi.fetchChatMessages(this@ChatActivity, chatId)
            messages.forEach { msg ->
                val displayText = try {
                    if (msg.encrypted) {
                        SignalSessionManager.decryptMessage(this@ChatActivity, msg.fromUid, msg.serializedMessage)
                    } else {
                        msg.serializedMessage
                    }
                } catch (e: Exception) {
                    "[unable to decrypt]"
                }
                adapter.addMessage(msg, displayText)
            }
        }
    }

    private suspend fun sendMessage(plain: String) {
        val serialized = SignalSessionManager.encryptMessage(this, recipientUid, plain)
        val msg = Message(
            id = UUID.randomUUID().toString(),
            fromUid = currentUid,
            toUid = recipientUid,
            serializedMessage = serialized,
            timestamp = System.currentTimeMillis(),
            encrypted = true
        )
        BackendApi.sendChatMessage(this, chatId, msg)
        adapter.addMessage(msg, plain)
    }
}
