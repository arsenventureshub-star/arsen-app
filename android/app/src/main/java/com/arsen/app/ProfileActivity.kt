package com.arsen.app

import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.arsen.app.auth.AuthManager
import com.arsen.app.backend.BackendApi
import com.arsen.app.data.User
import kotlinx.coroutines.launch

class ProfileActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_profile)

        val etName = findViewById<EditText>(R.id.et_display_name)
        val etAge = findViewById<EditText>(R.id.et_age)
        val etGender = findViewById<EditText>(R.id.et_gender)
        val etBio = findViewById<EditText>(R.id.et_bio)
        val btnSave = findViewById<Button>(R.id.btn_save_profile)

        val session = AuthManager.getCurrentUser(this)
        if (session == null) {
            Toast.makeText(this, "Please sign in to edit your profile.", Toast.LENGTH_SHORT).show()
            finish()
            return
        }

        lifecycleScope.launch {
            val profile = BackendApi.fetchUserProfile(this@ProfileActivity, session.uid)
            profile?.let {
                etName.setText(it.displayName)
                etAge.setText(if (it.age > 0) it.age.toString() else "")
                etGender.setText(it.gender)
                etBio.setText(it.bio)
            }
        }

        btnSave.setOnClickListener {
            val updated = User(
                uid = session.uid,
                email = session.email,
                displayName = etName.text.toString().trim(),
                age = etAge.text.toString().toIntOrNull() ?: 0,
                gender = etGender.text.toString().trim(),
                bio = etBio.text.toString().trim(),
                createdAt = System.currentTimeMillis()
            )
            lifecycleScope.launch {
                BackendApi.saveUserProfile(this@ProfileActivity, updated)
                Toast.makeText(this@ProfileActivity, "Profile saved", Toast.LENGTH_SHORT).show()
                finish()
            }
        }
    }
}
