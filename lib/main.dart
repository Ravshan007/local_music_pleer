import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home_widget/home_widget.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bloc/player/player_bloc.dart';
import 'presentation/pages/song_list_page.dart';
import 'widget/music_widget_service.dart';

const String _appGroupId = 'com.example.m_player';
const _widgetChannel = MethodChannel('music_player_widget/actions');

// Filter uchun global o'zgaruvchilar
String? _lastWidgetTitle;
bool? _lastWidgetIsPlaying;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  HomeWidget.setAppGroupId(_appGroupId);
  await initDependencies();

  // Widget tugmasi bosilganda Kotlin dan kelgan action
  _widgetChannel.setMethodCallHandler((call) async {
    if (call.method == 'widgetAction') {
      _handleAction(call.arguments as String?);
    }
  });

  // App widget orqali ochilganda
  final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
  if (initialUri != null) {
    _handleWidgetUri(initialUri);
  }

  // home_widget stream
  HomeWidget.widgetClicked.listen(_handleWidgetUri);

  // PlayerBloc stream — faqat muhim o'zgarishlarda yangilash
  sl<PlayerBloc>().stream.listen((state) async {
    final title = state.playerState.currentSong?.title;
    final isPlaying = state.playerState.isPlaying;

    // Faqat title o'zgarganda yangilash — isPlaying ni olib tashlaymiz
    if (title == _lastWidgetTitle) return;

    _lastWidgetTitle = title;
    _lastWidgetIsPlaying = isPlaying;

    // Yangi qo'shiq to'liq yuklanguncha kutish
    await Future.delayed(const Duration(milliseconds: 500));

    await MusicWidgetService.instance.updateWidget(state.playerState);
  });

  runApp(const MusicPlayerApp());
}

void _handleWidgetUri(Uri? uri) {
  if (uri == null) return;
  _handleAction(uri.host);
}

void _handleAction(String? action) {
  if (action == null) return;
  debugPrint('Widget action: $action');

  final bloc = sl<PlayerBloc>();
  switch (action) {
    case 'playPause':
      if (bloc.state.playerState.isPlaying) {
        bloc.add(const PauseEvent());
      } else {
        bloc.add(const ResumeEvent());
      }
    case 'next':
      bloc.add(const SkipNextEvent());
    case 'previous':
      bloc.add(const SkipPreviousEvent());
  }
}

class MusicPlayerApp extends StatelessWidget {
  const MusicPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>(
          create: (_) => sl<PlayerBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Musiqa Pleer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const SongListPage(),
      ),
    );
  }
}