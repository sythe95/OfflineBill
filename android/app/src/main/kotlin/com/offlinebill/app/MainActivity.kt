package com.offlinebill.app

import android.Manifest
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val reminders by lazy { BackupReminders(applicationContext) }
    private lateinit var backupChannel: MethodChannel
    private var dartReady = false
    private var permissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        backupChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "offlinebill/backup")
        backupChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "reminderStatus" -> result.success(reminders.status())
                "configureReminders" -> {
                    reminders.configure(call.argument<Boolean>("enabled")!!, call.argument<Boolean>("monthly")!!)
                    result.success(null)
                }
                "requestNotificationPermission" -> requestReminderPermission(result)
                "openNotificationSettings" -> {
                    val channelBlocked = reminders.appNotificationsAllowed && Build.VERSION.SDK_INT >= 26
                    val settings = if (channelBlocked) {
                        Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_CHANNEL_ID, BackupReminders.CHANNEL_ID)
                    } else {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    }
                    if (Build.VERSION.SDK_INT >= 26) {
                        settings.putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    } else {
                        settings.putExtra("app_package", packageName).putExtra("app_uid", applicationInfo.uid)
                    }
                    startActivity(settings)
                    result.success(null)
                }
                "takeReminderLaunch" -> {
                    dartReady = true
                    result.success(takeReminderLaunch())
                }
                "shareBackup" -> shareBackup(call.argument("bytes"), call.argument("filename"), result)
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        reminders.schedule()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (dartReady && takeReminderLaunch()) backupChannel.invokeMethod("openBackup", null)
    }

    private fun takeReminderLaunch(): Boolean {
        if (intent.action != BackupReminders.OPEN_BACKUP) return false
        intent.action = Intent.ACTION_MAIN
        return true
    }

    private fun requestReminderPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED &&
            !reminders.preferences.getBoolean(BackupReminders.PERMISSION_REQUESTED, false)
        ) {
            reminders.preferences.edit().putBoolean(BackupReminders.PERMISSION_REQUESTED, true).apply()
            permissionResult = result
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
        } else {
            result.success(reminders.status())
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1 && permissionResult != null) {
            reminders.schedule()
            permissionResult?.success(reminders.status())
            permissionResult = null
        }
    }

    private fun shareBackup(bytes: ByteArray?, filename: String?, result: MethodChannel.Result) {
        if (bytes == null || filename == null || !Regex("[A-Za-z0-9_-]+\\.obak").matches(filename)) {
            result.error("BACKUP_EXPORT", "Invalid backup file.", null)
            return
        }
        thread(name = "backup-export") {
            try {
                val directory = File(cacheDir, "shared_backups").apply { mkdirs() }
                val cutoff = System.currentTimeMillis() - TimeUnit.DAYS.toMillis(1)
                directory.listFiles()?.filter { it.lastModified() < cutoff }?.forEach { it.deleteRecursively() }
                val exportDirectory = File(directory, UUID.randomUUID().toString()).apply { mkdir() }
                val file = File(exportDirectory, filename).apply { writeBytes(bytes) }
                val uri = FileProvider.getUriForFile(this, "$packageName.backup_files", file)
                val share = Intent(Intent.ACTION_SEND).apply {
                    type = "application/octet-stream"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    clipData = ClipData.newRawUri(filename, uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                runOnUiThread {
                    try {
                        startActivity(Intent.createChooser(share, getString(R.string.share_backup)))
                        reminders.backupOfferedForSharing()
                        result.success(true)
                    } catch (error: Exception) {
                        result.error("BACKUP_EXPORT", "Could not open the backup share sheet.", null)
                    }
                }
            } catch (error: Exception) {
                runOnUiThread { result.error("BACKUP_EXPORT", "Could not prepare the backup for sharing.", null) }
            }
        }
    }
}

class BackupFileProvider : FileProvider()
