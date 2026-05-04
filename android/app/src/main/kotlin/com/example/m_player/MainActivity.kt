package com.example.m_player

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        MainApplication.flutterEngine = flutterEngine
        setupWidgetUpdateChannel()
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        MainApplication.flutterEngine = flutterEngine
        handleIntent(intent)
    }

    private fun setupWidgetUpdateChannel() {
        flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
            MethodChannel(messenger, "music_player_widget/update")
                .setMethodCallHandler { call, result ->
                    if (call.method == "forceUpdate") {
                        GlobalScope.launch(Dispatchers.Main) {
                            com.example.m_player.widget.MusicPlayerWidget
                                .forceUpdate(applicationContext)
                        }
                        result.success(null)
                    }
                }
        }
    }

    private fun handleIntent(intent: Intent?) {
        intent?.data?.let { uri ->
            flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
                MethodChannel(messenger, "music_player_widget/actions")
                    .invokeMethod("widgetAction", uri.host)
            }
        }
    }
}