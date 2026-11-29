package com.offlinebill.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

internal class BackupReminders(private val context: Context) {
    companion object {
        const val CHANNEL_ID = "backup_reminders"
        const val OPEN_BACKUP = "com.offlinebill.app.OPEN_BACKUP"
        const val PERMISSION_REQUESTED = "permission_requested"
        private const val NOTIFICATION_ID = 1
        private const val REMINDER_ALARM = "com.offlinebill.app.BACKUP_REMINDER_ALARM"
    }

    val preferences = context.getSharedPreferences("backup_reminders", Context.MODE_PRIVATE)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val notifications = context.getSystemService(NotificationManager::class.java)
    private val enabled get() = preferences.getBoolean("enabled", true)
    private val monthly get() = preferences.getBoolean("monthly", false)
    private val lastShared get() = preferences.getLong("last_shared", 0L)

    val appNotificationsAllowed get() = notifications.areNotificationsEnabled()
    val notificationsAllowed: Boolean
        get() = appNotificationsAllowed && (Build.VERSION.SDK_INT < 26 ||
            notifications.getNotificationChannel(CHANNEL_ID)?.importance != NotificationManager.IMPORTANCE_NONE)

    fun status(): Map<String, Any?> {
        val now = System.currentTimeMillis()
        val dueAt = nextDate(preferences.getLong("period_start", now))
        return mapOf(
            "enabled" to enabled,
            "monthly" to monthly,
            "notificationsAllowed" to notificationsAllowed,
            "due" to (enabled && now >= dueAt),
            "lastShared" to lastShared.takeIf { it > 0 },
        )
    }

    fun configure(enabled: Boolean, monthly: Boolean) {
        if (enabled == this.enabled && monthly == this.monthly) return
        preferences.edit()
            .putBoolean("enabled", enabled)
            .putBoolean("monthly", monthly)
            .putLong("period_start", System.currentTimeMillis())
            .remove("last_notification")
            .apply()
        notifications.cancel(NOTIFICATION_ID)
        schedule()
    }

    fun backupOfferedForSharing() {
        val now = System.currentTimeMillis()
        preferences.edit()
            .putLong("last_shared", now)
            .putLong("period_start", now)
            .remove("last_notification")
            .apply()
        notifications.cancel(NOTIFICATION_ID)
        schedule()
    }

    private fun nextDate(from: Long): Long = Calendar.getInstance().apply {
        timeInMillis = from
        if (monthly) add(Calendar.MONTH, 1) else add(Calendar.DAY_OF_MONTH, 7)
    }.timeInMillis

    private fun nextAlarm(): Long = nextDate(maxOf(
        preferences.getLong("period_start", System.currentTimeMillis()),
        preferences.getLong("last_notification", 0L),
    ))

    fun schedule() {
        if (!preferences.contains("period_start")) {
            preferences.edit().putLong("period_start", System.currentTimeMillis()).apply()
        }
        if (Build.VERSION.SDK_INT >= 26) {
            notifications.createNotificationChannel(NotificationChannel(
                CHANNEL_ID,
                context.getString(R.string.backup_reminders_channel),
                NotificationManager.IMPORTANCE_DEFAULT,
            ))
        }
        val alarm = PendingIntent.getBroadcast(
            context, 0, Intent(context, BackupReminderReceiver::class.java).setAction(REMINDER_ALARM),
            PendingIntent.FLAG_IMMUTABLE,
        )
        if (enabled && notificationsAllowed) {
            // Inexact delivery lets Android batch the alarm and avoids special access.
            alarms.set(AlarmManager.RTC_WAKEUP, nextAlarm(), alarm)
        } else {
            alarms.cancel(alarm)
        }
    }

    fun onAlarm() {
        val now = System.currentTimeMillis()
        if (enabled && notificationsAllowed && now >= nextAlarm()) {
            val open = PendingIntent.getActivity(
                context, 0,
                Intent(context, MainActivity::class.java).setAction(OPEN_BACKUP)
                    .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP),
                PendingIntent.FLAG_IMMUTABLE,
            )
            @Suppress("DEPRECATION")
            val notification = if (Build.VERSION.SDK_INT >= 26) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                Notification.Builder(context)
            }
            notifications.notify(NOTIFICATION_ID, notification
                .setSmallIcon(R.drawable.ic_backup_notification)
                .setContentTitle(context.getString(R.string.backup_reminder_title))
                .setContentText(context.getString(R.string.backup_reminder_body))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build())
            preferences.edit().putLong("last_notification", now).apply()
        }
        schedule()
    }

    internal fun receive(action: String?) {
        if (action == REMINDER_ALARM) onAlarm() else schedule()
    }
}

class BackupReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        BackupReminders(context).receive(intent.action)
    }
}
