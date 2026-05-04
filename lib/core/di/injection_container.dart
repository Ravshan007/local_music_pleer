import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/datasources/audio_player_datasource.dart';
import '../../data/datasources/local_music_datasource.dart';
import '../../data/repositories/song_repository_impl.dart';
import '../../domain/repositories/song_repository.dart';
import '../../domain/usecases/get_all_songs.dart';
import '../../presentation/bloc/player/player_bloc.dart';
import '../../presentation/bloc/song_list/song_list_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ─── External ─────────────────────────────────
  sl.registerLazySingleton(() => AudioPlayer());

  // ─── DataSources ──────────────────────────────
  sl.registerLazySingleton<LocalMusicDataSource>(
        () => LocalMusicDataSourceImpl(),
  );
  sl.registerLazySingleton<AudioPlayerDataSource>(
        () => AudioPlayerDataSourceImpl(sl()),
  );

  // ─── Repositories ─────────────────────────────
  sl.registerLazySingleton<SongRepository>(
        () => SongRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<PlayerRepository>(
        () => PlayerRepositoryImpl(sl()),
  );

  // ─── Use Cases ────────────────────────────────
  sl.registerLazySingleton(() => GetAllSongs(sl()));
  sl.registerLazySingleton(() => SearchSongs(sl()));
  sl.registerLazySingleton(() => PlaySong(sl()));
  sl.registerLazySingleton(() => PausePlayer(sl()));
  sl.registerLazySingleton(() => ResumePlayer(sl()));
  sl.registerLazySingleton(() => StopPlayer(sl()));
  sl.registerLazySingleton(() => SeekPlayer(sl()));
  sl.registerLazySingleton(() => SkipNext(sl()));
  sl.registerLazySingleton(() => SkipPrevious(sl()));
  sl.registerLazySingleton(() => SetVolume(sl()));
  sl.registerLazySingleton(() => ToggleShuffle(sl()));
  sl.registerLazySingleton(() => SetRepeat(sl()));
  sl.registerLazySingleton(() => GetPlayerStateStream(sl()));

  // ─── BLoCs ────────────────────────────────────
  sl.registerFactory(() => SongListBloc(
    getAllSongs: sl(),
    searchSongs: sl(),
  ));
  sl.registerLazySingleton(() => PlayerBloc(
    playSong: sl(),
    pausePlayer: sl(),
    resumePlayer: sl(),
    stopPlayer: sl(),
    seekPlayer: sl(),
    skipNext: sl(),
    skipPrevious: sl(),
    setVolume: sl(),
    toggleShuffle: sl(),
    setRepeat: sl(),
    getPlayerStateStream: sl(),
  ));
}
