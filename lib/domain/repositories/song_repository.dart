// lib/domain/repositories/song_repository.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/song.dart';
import '../entities/player_state_entity.dart';

/// SOLID: Dependency Inversion — abstraktsiya, implementatsiya emas
/// Domain layer data layer haqida hech narsa bilmaydi
abstract class SongRepository {
  /// Qurilmadagi barcha qo'shiqlarni olish
  Future<Either<Failure, List<Song>>> getAllSongs();

  /// Qo'shiq bo'yicha qidirish
  Future<Either<Failure, List<Song>>> searchSongs(String query);

  /// Albom bo'yicha qo'shiqlarni olish
  Future<Either<Failure, List<Song>>> getSongsByAlbum(int albumId);
}

// lib/domain/repositories/player_repository.dart


abstract class PlayerRepository {
  /// Player holati stream
  Stream<PlayerStateEntity> get playerStateStream;

  Future<void> play(Song song, {List<Song>? queue, int index = 0});
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seekTo(Duration position);
  Future<void> skipToNext();
  Future<void> skipToPrevious();
  Future<void> setVolume(double volume);
  Future<void> setShuffle(bool enabled);
  Future<void> setRepeatMode(RepeatMode mode);
  Future<void> skipToIndex(int index);

  PlayerStateEntity get currentState;
}
