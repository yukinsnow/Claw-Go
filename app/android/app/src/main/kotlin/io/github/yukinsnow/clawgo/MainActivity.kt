package io.github.yukinsnow.clawgo

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var notifications: ClawNotifications? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        ClawFiles(this, messenger)
        notifications = ClawNotifications(this, messenger).also { it.opened(intent) }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        notifications?.opened(intent)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        notifications?.permissionAnswered(requestCode)
    }
}
