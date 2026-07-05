package com.arsen.app

import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.arsen.app.auth.AuthManager
import com.arsen.app.backend.BackendApi
import com.arsen.app.data.Report
import kotlinx.coroutines.launch
import java.util.UUID

class ReportActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_report)

        val etReason = findViewById<EditText>(R.id.et_report_reason)
        val btnSubmit = findViewById<Button>(R.id.btn_submit_report)
        val reportedUid = intent.getStringExtra("reportedUid") ?: return
        val currentUid = AuthManager.getCurrentUser(this)?.uid ?: return

        btnSubmit.setOnClickListener {
            val reason = etReason.text.toString().trim()
            if (reason.isEmpty()) {
                Toast.makeText(this, "Please enter a reason", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }
            val report = Report(
                id = UUID.randomUUID().toString(),
                reporterUid = currentUid,
                reportedUid = reportedUid,
                reason = reason,
                evidence = emptyList(),
                createdAt = System.currentTimeMillis()
            )
            lifecycleScope.launch {
                BackendApi.submitReport(this@ReportActivity, report)
                Toast.makeText(this@ReportActivity, "Report submitted", Toast.LENGTH_SHORT).show()
                finish()
            }
        }
    }
}
