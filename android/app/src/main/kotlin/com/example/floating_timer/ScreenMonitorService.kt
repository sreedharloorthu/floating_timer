package com.example.floating_timer

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder

class ScreenMonitorService : Service() {
    private val channelId = "floating_timer_screen_monitor"
    private val notificationId = 1201
    private val counterKey = "flutter.screenEventCounter"
    private val eventKey = "flutter.screenEvent"
    private val timeKey = "flutter.screenEventTimestamp"
    private val prefsName = "FlutterSharedPreferences"
    private var receiver: BroadcastReceiver? = null

    override fun onCreate() {
        super.onCreate()
        receiver = ScreenEventReceiver()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(receiver, filter)
        startForeground(notificationId, buildNotification())
    }

    override fun onDestroy() {
        receiver?.let { unregisterReceiver(it) }
        receiver = null
        super.onDestroy()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun buildNotification(): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Floating Timer Monitor",
                NotificationManager.IMPORTANCE_MIN
            )
            manager.createNotificationChannel(channel)
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, channelId)
        } else {
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("Floating Timer")
            .setContentText("Monitoring screen state")
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .build()
    }
}
