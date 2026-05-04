package com.example.m_player.widget

import android.content.Context
import android.content.Intent
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.action.actionSendBroadcast
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch

class MusicPlayerWidget : GlanceAppWidget() {

    companion object {
        suspend fun forceUpdate(context: Context) {
            try {
                val manager = GlanceAppWidgetManager(context)
                val ids = manager.getGlanceIds(MusicPlayerWidget::class.java)
                android.util.Log.d("MusicWidget", "forceUpdate: ${ids.size} ta widget topildi")
                ids.forEach { id ->
                    android.util.Log.d("MusicWidget", "update chaqirilmoqda: $id")
                    MusicPlayerWidget().update(context, id)
                    android.util.Log.d("MusicWidget", "update tugadi: $id")
                }
            } catch (e: Exception) {
                android.util.Log.e("MusicWidget", "forceUpdate xato: $e")
            }
        }
    }

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val data = es.antonborri.home_widget.HomeWidgetPlugin.getData(context)

        val title     = data.getString("title", "Ijro yo'q") ?: "Ijro yo'q"
        val artist    = data.getString("artist", "—") ?: "—"
        val isPlaying = data.getBoolean("isPlaying", false)

        // DEBUG — qaysi ma'lumot o'qilayapti
        android.util.Log.d("MusicWidget", "provideGlance: title=$title, isPlaying=$isPlaying")

        val rawProgress = try {
            data.getString("progress", "0.0")?.toFloat() ?: 0f
        } catch (e: Exception) { 0f }

        val progress = rawProgress.coerceIn(0f, 1f)

        provideContent {
            MusicWidgetContent(
                context   = context,
                title     = title,
                artist    = artist,
                isPlaying = isPlaying,
                progress  = progress,
            )
        }
    }
}

@androidx.compose.runtime.Composable
fun MusicWidgetContent(
    context: Context,
    title: String,
    artist: String,
    isPlaying: Boolean,
    progress: Float,
) {
    fun makeIntent(action: String): Intent =
        Intent(context, MusicPlayerWidgetReceiver::class.java).also {
            it.action = action
        }

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ColorProvider(Color(0x50FFFFFF)))
            .padding(16.dp),
        contentAlignment = Alignment.TopStart,
    ) {
        Column(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.Vertical.Top,
        ) {

            Text(
                text = "MUSIQA",
                style = TextStyle(
                    color      = ColorProvider(Color.White.copy(alpha = 0.6f)),
                    fontSize   = 9.sp,
                    fontWeight = FontWeight.Medium,
                ),
            )

            Spacer(modifier = GlanceModifier.height(8.dp))

            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                verticalAlignment = Alignment.Vertical.CenterVertically,
            ) {
                Box(
                    modifier = GlanceModifier
                        .size(52.dp)
                        .background(ColorProvider(Color.White.copy(alpha = 0.2f))),
                    contentAlignment = Alignment.Center,
                ) {}

                Spacer(modifier = GlanceModifier.width(12.dp))

                Column(modifier = GlanceModifier.defaultWeight()) {
                    Text(
                        text = title,
                        maxLines = 1,
                        style = TextStyle(
                            color      = ColorProvider(Color.White),
                            fontSize   = 14.sp,
                            fontWeight = FontWeight.Bold,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.height(2.dp))
                    Text(
                        text = artist,
                        maxLines = 1,
                        style = TextStyle(
                            color    = ColorProvider(Color.White.copy(alpha = 0.65f)),
                            fontSize = 12.sp,
                        ),
                    )
                }
            }

            Spacer(modifier = GlanceModifier.height(12.dp))

            // Progress bar
            Box(
                modifier = GlanceModifier
                    .fillMaxWidth()
                    .height(3.dp)
                    .background(ColorProvider(Color.White.copy(alpha = 0.2f))),
            ) {
                Box(
                    modifier = GlanceModifier
                        .fillMaxHeight()
                        .width(if (progress > 0f) (progress * 200).dp else 0.dp)
                        .background(ColorProvider(Color.White)),
                ) {}
            }

            Spacer(modifier = GlanceModifier.height(12.dp))

            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                horizontalAlignment = Alignment.Horizontal.CenterHorizontally,
                verticalAlignment   = Alignment.Vertical.CenterVertically,
            ) {
                // Previous
                Box(
                    modifier = GlanceModifier
                        .size(36.dp)
                        .clickable(actionSendBroadcast(makeIntent("ACTION_PREVIOUS"))),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = "⏮",
                        style = TextStyle(
                            color    = ColorProvider(Color.White),
                            fontSize = 20.sp,
                        ),
                    )
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                // Play / Pause
                Box(
                    modifier = GlanceModifier
                        .size(48.dp)
                        .clickable(actionSendBroadcast(makeIntent("ACTION_PLAY_PAUSE"))),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = if (isPlaying) "◼︎" else "▶",
                        style = TextStyle(
                            color    = ColorProvider(Color.White),
                            fontSize = 26.sp,
                        ),
                    )
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                // Next
                Box(
                    modifier = GlanceModifier
                        .size(36.dp)
                        .clickable(actionSendBroadcast(makeIntent("ACTION_NEXT"))),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = "⏭",
                        style = TextStyle(
                            color    = ColorProvider(Color.White),
                            fontSize = 20.sp,
                        ),
                    )
                }
            }
        }
    }
}

class MusicPlayerWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = MusicPlayerWidget()

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        val action = when (intent.action) {
            "ACTION_PLAY_PAUSE" -> "playPause"
            "ACTION_NEXT"       -> "next"
            "ACTION_PREVIOUS"   -> "previous"
            else -> return
        }

        // playPause uchun darhol icon o'zgartirish
        if (action == "playPause") {
            val data = es.antonborri.home_widget.HomeWidgetPlugin.getData(context)
            val isPlaying = data.getBoolean("isPlaying", false)
            data.edit().putBoolean("isPlaying", !isPlaying).apply()
        }

        // Barcha tugmalar uchun darhol render
        GlobalScope.launch(Dispatchers.Main) {
            MusicPlayerWidget.forceUpdate(context)
        }

        // Flutter ga broadcast
        val broadcastIntent = Intent("com.example.m_player.WIDGET_ACTION").apply {
            setPackage(context.packageName)
            putExtra("action", action)
        }
        context.sendBroadcast(broadcastIntent)
    }
}