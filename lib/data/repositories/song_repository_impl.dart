// lib/data/repositories/song_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/local_music_datasource.dart';
// lib/data/repositories/player_repository_impl.dart
import '../../domain/entities/player_state_entity.dart';
import '../datasources/audio_player_datasource.dart';

/// SOLID: Liskov Substitution — SongRepository'ni to'liq implement qiladi
/// Dependency Inversion — abstraktsiyaga bog'liq
class SongRepositoryImpl implements SongRepository {
  final LocalMusicDataSource _dataSource;

  const SongRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<Song>>> getAllSongs() async {
    try {
      final songs = await _dataSource.getAllSongs();
      if (songs.isEmpty) return const Left(EmptySongsFailure());
      return Right(songs.map((m) => m.toEntity()).toList());
    } on PermissionFailure catch (e) {
      return Left(e);
    } on StorageFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Song>>> searchSongs(String query) async {
    try {
      final songs = await _dataSource.searchSongs(query);
      return Right(songs.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Song>>> getSongsByAlbum(int albumId) async {
    try {
      final allSongs = await _dataSource.getAllSongs();
      final filtered = allSongs
          .where((s) => s.albumId == albumId)
          .map((m) => m.toEntity())
          .toList();
      return Right(filtered);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }
}



class PlayerRepositoryImpl implements PlayerRepository {
  final AudioPlayerDataSource _dataSource;

  const PlayerRepositoryImpl(this._dataSource);

  @override
  Stream<PlayerStateEntity> get playerStateStream => _dataSource.stateStream;

  @override
  PlayerStateEntity get currentState => _dataSource.currentState;

  @override
  Future<void> play(Song song, {List<Song>? queue, int index = 0}) =>
      _dataSource.play(song, queue: queue, index: index);

  @override
  Future<void> pause() => _dataSource.pause();

  @override
  Future<void> resume() => _dataSource.resume();

  @override
  Future<void> stop() => _dataSource.stop();

  @override
  Future<void> seekTo(Duration position) => _dataSource.seekTo(position);

  @override
  Future<void> skipToNext() => _dataSource.skipToNext();

  @override
  Future<void> skipToPrevious() => _dataSource.skipToPrevious();

  @override
  Future<void> setVolume(double volume) => _dataSource.setVolume(volume);

  @override
  Future<void> setShuffle(bool enabled) => _dataSource.setShuffle(enabled);

  @override
  Future<void> setRepeatMode(RepeatMode mode) =>
      _dataSource.setRepeatMode(mode);

  @override
  Future<void> skipToIndex(int index) => _dataSource.skipToIndex(index);
}
