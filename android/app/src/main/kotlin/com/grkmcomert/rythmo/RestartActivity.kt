package com.grkmcomert.rythmo

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Process

/** Ayrı süreçte çalışır: ana süreci kapatır, uygulamayı baştan açar, kendini bitirir. */
class RestartActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val pid = intent.getIntExtra(PID, 0)
        if (pid > 0) Process.killProcess(pid)
        startActivity(
            Intent(this, MainActivity::class.java)
                .setAction(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        )
        finish()
        Runtime.getRuntime().exit(0)
    }

    companion object {
        const val PID = "pid"
    }
}
