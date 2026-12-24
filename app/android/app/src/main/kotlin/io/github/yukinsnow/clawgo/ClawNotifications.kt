package io.github.yukinsnow.clawgo

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * `claw/notifications`: alerts for events that reached this device, and one quiet ongoing
 * notification for running tasks (what the Live Activity is on iOS). There is no push service.
 */
class ClawNotifications(private val activity: Activity, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "claw/notifications").also { it.setMethodCallHandler(this) }
    private val manager = activity.getSystemService(NotificationManager::class.java)
    private var asking: MethodChannel.Result? = null
    private var pendingTap: Map<String, String>? = null
    private var listening = false

    init {
        manager.createNotificationChannels(
            listOf(
                NotificationChannel(ALERTS, activity.getString(R.string.channel_alerts), NotificationManager.IMPORTANCE_HIGH),
                NotificationChannel(TASKS, activity.getString(R.string.channel_tasks), NotificationManager.IMPORTANCE_LOW)
                    .apply { setShowBadge(false) },
            ),
        )
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status())
            "request" -> request(result)
            "listen" -> {
                listening = true
                result.success(pendingTap)
                pendingTap = null
            }
            "show" -> show(call, result)
            "live" -> {
                live(call.argument<Int>("count") ?: 0, call.argument<String>("title") ?: "", call.argument<Boolean>("queued") == true)
                result.success(null)
            }
            "cancelAll" -> {
                manager.activeNotifications.filter { it.id == ALERT_ID }.forEach { manager.cancel(it.tag, it.id) }
                result.success(null)
            }
            "settings" -> {
                activity.startActivity(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName),
                )
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun status() = mapOf("native" to true, "enabled" to manager.areNotificationsEnabled())

    private fun request(result: MethodChannel.Result) {
        if (manager.areNotificationsEnabled() || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return result.success(status())
        }
        asking?.success(status())
        asking = result
        activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST)
    }

    fun permissionAnswered(code: Int) {
        if (code != REQUEST) return
        asking?.success(status())
        asking = null
    }

    private fun show(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<String>("id")
        val target = call.argument<Map<String, String>>("target")
        if (id.isNullOrEmpty() || target == null) return result.error("invalid", "Invalid notification", null)
        val open = launchIntent().setIdentifier(id)
        for (key in TARGET) open.putExtra(PREFIX + key, target[key])
        manager.notify(
            id,
            ALERT_ID,
            Notification.Builder(activity, ALERTS)
                .setSmallIcon(R.drawable.ic_claw)
                .setColor(COLOR)
                .setContentTitle(call.argument<String>("title") ?: "Claw-Go")
                .setContentText(call.argument<String>("body"))
                .setAutoCancel(true)
                .setContentIntent(pending(open))
                .build(),
        )
        result.success(null)
    }

    private fun live(count: Int, title: String, queued: Boolean) {
        if (count == 0) return manager.cancel(LIVE_ID)
        if (!manager.areNotificationsEnabled()) return
        val text = when {
            count > 1 -> activity.getString(R.string.tasks_running, count)
            queued -> activity.getString(R.string.task_queued)
            else -> activity.getString(R.string.task_running)
        }
        manager.notify(
            LIVE_ID,
            Notification.Builder(activity, TASKS)
                .setSmallIcon(R.drawable.ic_claw)
                .setColor(COLOR)
                .setContentTitle(title)
                .setContentText(text)
                .setCategory(Notification.CATEGORY_PROGRESS)
                .setProgress(0, 0, true)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                // The app refreshes it every minute; without the app it must not linger.
                .setTimeoutAfter(90_000)
                .setContentIntent(pending(launchIntent()))
                .build(),
        )
    }

    /** The activity was started or brought back by [intent]; a tapped alert carries its target. */
    fun opened(intent: Intent?) {
        if (intent?.hasExtra(PREFIX + TARGET[0]) != true) return
        val target = TARGET.associateWith { intent.getStringExtra(PREFIX + it) ?: "" }
        for (key in TARGET) intent.removeExtra(PREFIX + key)
        if (listening) channel.invokeMethod("tap", target) else pendingTap = target
    }

    private fun launchIntent() =
        Intent(activity, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)

    private fun pending(intent: Intent) = PendingIntent.getActivity(
        activity, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private companion object {
        const val ALERTS = "alerts"
        const val TASKS = "tasks"
        const val ALERT_ID = 1
        const val LIVE_ID = 2
        const val REQUEST = 7301
        const val PREFIX = "claw.target."
        const val COLOR = 0xFFDF6A57.toInt()
        val TARGET = listOf("backend", "host", "session")
    }
}
