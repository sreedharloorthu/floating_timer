package com.example.floating_timer

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class ScreenEventReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val event = when (action) {
            Intent.ACTION_SCREEN_OFF -> "screen_off"
            Intent.ACTION_SCREEN_ON -> "screen_on"
            Intent.ACTION_USER_PRESENT -> "user_present"
            else -> return
        }

        val prefs = context.getSharedPreferences(
            "FlutterSharedPreferences",
            Context.MODE_PRIVATE
        )
        val counterKey = "flutter.screenEventCounter"
        val eventKey = "flutter.screenEvent"
        val timeKey = "flutter.screenEventTimestamp"

        val counter = prefs.getInt(counterKey, 0) + 1
        prefs.edit()
            .putInt(counterKey, counter)
            .putString(eventKey, event)
            .putLong(timeKey, System.currentTimeMillis())
            .apply()
    }
}
