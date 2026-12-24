package com.kodjodevf.mangayomi

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Process

/**
 * YomiHub 0.7.4: opens the app again in a fresh process.
 *
 * A second Flutter engine in one process never gets past the logo: opening the
 * database does not return. That happens when Android destroys the activity but
 * keeps the process (a VPN or download service, "Don't keep activities"). This
 * activity lives in its own process, ends the old one and starts MainActivity.
 */
class YomiRestartActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val oldPid = intent.getIntExtra(PID, -1)
        if (oldPid > 0 && oldPid != Process.myPid()) Process.killProcess(oldPid)
        @Suppress("DEPRECATION")
        val target = intent.getParcelableExtra<Intent>(TARGET) ?: Intent(Intent.ACTION_MAIN)
        target.setClass(this, MainActivity::class.java)
        target.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        startActivity(target)
        finish()
        Runtime.getRuntime().exit(0)
    }

    companion object {
        private const val PID = "yh.restart.pid"
        private const val TARGET = "yh.restart.target"

        fun start(context: Context, target: Intent?) {
            context.startActivity(
                Intent(context, YomiRestartActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
                    .putExtra(PID, Process.myPid())
                    .putExtra(TARGET, Intent(target ?: Intent(Intent.ACTION_MAIN)))
            )
        }
    }
}
