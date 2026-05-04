import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../domain/entities/player_state_entity.dart';

const String _androidWidgetName =
    'com.example.m_player.widget.MusicPlayerWidgetReceiver';

// Kotlin ga forceUpdate buyrug'i yuborish uchun channel
const _widgetUpdateChannel = MethodChannel('music_player_widget/update');

class MusicWidgetService {
  MusicWidgetService._();
  static final MusicWidgetService instance = MusicWidgetService._();

  String? _lastTitle;
  bool? _lastIsPlaying;

  Future<void> updateWidget(PlayerStateEntity state) async {
    try {
      final song = state.currentSong;
      final title = song?.title ?? "Ijro yo'q";
      final artist = song?.artist ?? '—';
      final isPlaying = state.isPlaying;
      final progress = state.progress.clamp(0.0, 1.0);

      // title yoki isPlaying o'zgarmagan bo'lsa — o'tkazib yuborish
      if (title == _lastTitle && isPlaying == _lastIsPlaying) return;

      _lastTitle = title;
      _lastIsPlaying = isPlaying;

      debugPrint('=== saveWidgetData: $title, isPlaying: $isPlaying ===');

      await Future.wait([
        HomeWidget.saveWidgetData<String>('title', title),
        HomeWidget.saveWidgetData<String>('artist', artist),
        HomeWidget.saveWidgetData<bool>('isPlaying', isPlaying),
        HomeWidget.saveWidgetData<String>('progress', progress.toString()),
      ]);

      debugPrint('=== saveWidgetData tugadi, forceUpdate chaqirilmoqda ===');
      await _widgetUpdateChannel.invokeMethod('forceUpdate');

    } catch (e) {
      debugPrint('Widget xato: $e');
    }
  }

  static Future<void> handleWidgetAction(Uri? uri) async {
    if (uri == null) return;
  }
}