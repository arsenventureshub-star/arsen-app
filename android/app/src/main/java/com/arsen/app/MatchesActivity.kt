package com.arsen.app

import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.arsen.app.auth.AuthManager
import com.arsen.app.backend.BackendApi
import com.arsen.app.data.Match
import com.arsen.app.data.User
import kotlinx.coroutines.launch

class MatchesActivity : AppCompatActivity() {
    private val users = mutableListOf<User>()
    private lateinit var adapter: MatchAdapter
    private var currentUid: String? = null
    private var isGuest: Boolean = true

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_matches)

        val session = AuthManager.getCurrentUser(this)
        currentUid = session?.uid
        isGuest = session?.isGuest ?: true

        adapter = MatchAdapter(users) { user ->
            if (currentUid == null || isGuest) {
                Toast.makeText(this, "Sign in to start a chat", Toast.LENGTH_SHORT).show()
            } else {
                createMatchAndOpenChat(user)
            }
        }

        findViewById<RecyclerView>(R.id.rv_matches).apply {
            layoutManager = LinearLayoutManager(this@MatchesActivity)
            adapter = this@MatchesActivity.adapter
        }

        loadUsers()
    }

    private fun loadUsers() {
        lifecycleScope.launch {
            val loaded = BackendApi.fetchMatches(this@MatchesActivity, currentUid)
            users.clear()
            users.addAll(loaded)
            adapter.notifyDataSetChanged()
        }
    }

    private fun createMatchAndOpenChat(other: User) {
        val uid = currentUid ?: return
        val matchId = listOf(uid, other.uid).sorted().joinToString("_")
        val match = Match(id = matchId, userA = uid, userB = other.uid)

        lifecycleScope.launch {
            BackendApi.createMatch(this@MatchesActivity, match)
            val intent = Intent(this@MatchesActivity, ChatActivity::class.java).apply {
                putExtra("chatId", "chat_$matchId")
                putExtra("recipientUid", other.uid)
            }
            startActivity(intent)
        }
    }
}
