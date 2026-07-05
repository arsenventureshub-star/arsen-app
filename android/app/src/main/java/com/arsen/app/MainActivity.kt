package com.arsen.app

import android.content.Intent
import android.os.Bundle
import android.widget.Button
import androidx.appcompat.app.AppCompatActivity
import com.arsen.app.auth.AuthActivity
import com.arsen.app.auth.AuthManager

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        findViewById<Button>(R.id.btn_sign_in).setOnClickListener {
            startActivity(Intent(this, AuthActivity::class.java))
        }

        findViewById<Button>(R.id.btn_guest).setOnClickListener {
            startActivity(Intent(this, GuestActivity::class.java))
        }

        findViewById<Button>(R.id.btn_matches).setOnClickListener {
            startActivity(Intent(this, MatchesActivity::class.java))
        }

        findViewById<Button>(R.id.btn_profile).setOnClickListener {
            if (AuthManager.isSignedIn(this)) {
                startActivity(Intent(this, ProfileActivity::class.java))
            } else {
                startActivity(Intent(this, AuthActivity::class.java))
            }
        }
    }
}
