package com.example.m_player

import android.app.Application
import io.flutter.embedding.engine.FlutterEngine

class MainApplication : Application() {
    companion object {
        var flutterEngine: FlutterEngine? = null
    }

    override fun onCreate() {
        super.onCreate()
        // FlutterEngine MainActivity tomonidan o'rnatiladi
    }
}