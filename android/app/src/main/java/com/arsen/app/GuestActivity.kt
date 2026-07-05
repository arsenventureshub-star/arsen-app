package com.arsen.app

import android.content.Intent
import android.os.Bundle
import android.widget.Button
import androidx.appcompat.app.AppCompatActivity

class GuestActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_guest)

        findViewById<Button>(R.id.btn_guest_sign_in).setOnClickListener {
            // Navigate back to main for sign-in
            startActivity(Intent(this, MainActivity::class.java))
            finish()
        }

        findViewById<Button>(R.id.btn_guest_continue).setOnClickListener {
            // Continue to a read-only matches preview or info screen
            // For now, open a simple info screen (reuse MatchesActivity if user signs in later)
            startActivity(Intent(this, MatchesActivity::class.java))
        }
    }
}
