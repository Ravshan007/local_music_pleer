package com.example.m_player

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.example.m_player.widget.MusicPlayerWidget
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

class WidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.getStringExtra("action") ?: return
        android.util.Log.d("WidgetAction", "action: $action")

        val appContext = context.applicationContext

        // Flutter ga yuborish
        val flutterEngine = MainApplication.flutterEngine
        if (flutterEngine != null) {
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                MethodChannel(
                    flutterEngine.dartExecutor.binaryMessenger,
                    "music_player_widget/actions"
                ).invokeMethod("widgetAction", action)
            }
        }

        // Flutter action bajaradi + SharedPreferences ga yozadi
        // keyin widget yangilanadi
        CoroutineScope(Dispatchers.Main).launch {
            delay(1500) // Flutter yozib bo'lguncha kutish
            android.util.Log.d("WidgetAction", "forceUpdate chaqirilmoqda...")
            MusicPlayerWidget.forceUpdate(appContext)
            android.util.Log.d("WidgetAction", "forceUpdate tugadi")
        }
    }
}