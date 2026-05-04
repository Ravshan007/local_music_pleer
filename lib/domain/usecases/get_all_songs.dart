// lib/domain/usecases/get_all_songs.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/song.dart';
import '../repositories/song_repository.dart';
// lib/domain/usecases/play_song.dart
import '../entities/player_state_entity.dart';
import '../repositories/song_repository.dart';

/// SOLID: Single Responsibility — faqat barcha qo'shiqlarni olish
/// KISS: Oddiy va aniq
class GetAllSongs implements UseCase<List<Song>, NoParams> {
  final SongRepository _repository;

  const GetAllSongs(this._repository);

  @override
  Future<Either<Failure, List<Song>>> call(NoParams params) {
    return _repository.getAllSongs();
  }
}

// lib/domain/usecases/search_songs.dart
class SearchParams {
  final String query;
  const SearchParams({required this.query});
}

class SearchSongs implements UseCase<List<Song>, SearchParams> {
  final SongRepository _repository;

  const SearchSongs(this._repository);

  @override
  Future<Either<Failure, List<Song>>> call(SearchParams params) {
    return _repository.searchSongs(params.query);
  }
}



class PlaySongParams {
  final Song song;
  final List<Song>? queue;
  final int index;

  const PlaySongParams({
    required this.song,
    this.queue,
    this.index = 0,
  });
}

class PlaySong {
  final PlayerRepository _repository;

  const PlaySong(this._repository);

  Future<void> call(PlaySongParams params) {
    return _repository.play(
      params.song,
      queue: params.queue,
      index: params.index,
    );
  }
}

// lib/domain/usecases/control_player.dart
/// KISS: Har bir action uchun oddiy usecase
class PausePlayer {
  final PlayerRepository _repository;
  const PausePlayer(this._repository);
  Future<void> call() => _repository.pause();
}

class ResumePlayer {
  final PlayerRepository _repository;
  const ResumePlayer(this._repository);
  Future<void> call() => _repository.resume();
}

class StopPlayer {
  final PlayerRepository _repository;
  const StopPlayer(this._repository);
  Future<void> call() => _repository.stop();
}

class SeekPlayer {
  final PlayerRepository _repository;
  const SeekPlayer(this._repository);
  Future<void> call(Duration position) => _repository.seekTo(position);
}

class SkipNext {
  final PlayerRepository _repository;
  const SkipNext(this._repository);
  Future<void> call() => _repository.skipToNext();
}

class SkipPrevious {
  final PlayerRepository _repository;
  const SkipPrevious(this._repository);
  Future<void> call() => _repository.skipToPrevious();
}

class SetVolume {
  final PlayerRepository _repository;
  const SetVolume(this._repository);
  Future<void> call(double volume) => _repository.setVolume(volume);
}

class ToggleShuffle {
  final PlayerRepository _repository;
  const ToggleShuffle(this._repository);
  Future<void> call(bool enabled) => _repository.setShuffle(enabled);
}

class SetRepeat {
  final PlayerRepository _repository;
  const SetRepeat(this._repository);
  Future<void> call(RepeatMode mode) => _repository.setRepeatMode(mode);
}

class GetPlayerStateStream {
  final PlayerRepository _repository;
  const GetPlayerStateStream(this._repository);
  Stream<PlayerStateEntity> call() => _repository.playerStateStream;
}
