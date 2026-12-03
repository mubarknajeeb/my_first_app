package com.example.my_first_app

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val storageChannelName = "com.example.my_first_app/local_storage"
    private val notificationChannelName = "com.example.my_first_app/notifications"
    private val launcherChannelName = "com.example.my_first_app/launcher"
    private val prefsName = "my_first_app_storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, storageChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getString" -> {
                        val key = call.argument<String>("key")
                        if (key == null) {
                            result.error("INVALID_KEY", "Key is required", null)
                        } else {
                            result.success(prefs.getString(key, null))
                        }
                    }
                    "setString" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        if (key == null || value == null) {
                            result.error("INVALID_ARGS", "Key and value are required", null)
                        } else {
                            prefs.edit().putString(key, value).apply()
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notificationChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val granted = checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                                PackageManager.PERMISSION_GRANTED
                            if (!granted) {
                                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
                            }
                            result.success(granted)
                        } else {
                            result.success(true)
                        }
                    }
                    "scheduleReminder" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val title = call.argument<String>("title") ?: "تذكير بمهمة"
                        val body = call.argument<String>("body") ?: "حان موعد تنفيذ مهمتك"
                        val triggerAtMillis = call.argument<Number>("triggerAtMillis")?.toLong()

                        if (triggerAtMillis == null) {
                            result.error("INVALID_TIME", "triggerAtMillis is required", null)
                            return@setMethodCallHandler
                        }

                        ensureNotificationChannel()
                        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        val intent = Intent(applicationContext, TaskReminderReceiver::class.java).apply {
                            putExtra(TaskReminderReceiver.EXTRA_ID, id)
                            putExtra(TaskReminderReceiver.EXTRA_TITLE, title)
                            putExtra(TaskReminderReceiver.EXTRA_BODY, body)
                        }
                        val pendingIntent = PendingIntent.getBroadcast(
                            applicationContext,
                            id,
                            intent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        alarmManager.setAndAllowWhileIdle(
                            AlarmManager.RTC_WAKEUP,
                            triggerAtMillis,
                            pendingIntent
                        )
                        result.success(true)
                    }
                    "cancelReminder" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        val intent = Intent(applicationContext, TaskReminderReceiver::class.java)
                        val pendingIntent = PendingIntent.getBroadcast(
                            applicationContext,
                            id,
                            intent,
                            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                        )
                        if (pendingIntent != null) {
                            alarmManager.cancel(pendingIntent)
                            pendingIntent.cancel()
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, launcherChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                TaskReminderReceiver.CHANNEL_ID,
                "تذكيرات المهام",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "إشعارات مواعيد المهام المجدولة"
            }
            manager.createNotificationChannel(channel)
        }
    }
}
