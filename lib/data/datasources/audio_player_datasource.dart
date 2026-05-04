import 'dart:async';
import 'package:just_audio/just_audio.dart';
import '../../domain/entities/player_state_entity.dart';
import '../../domain/entities/song.dart';

abstract class AudioPlayerDataSource {
  Stream<PlayerStateEntity> get stateStream;
  Future<void> play(Song song, {List<Song>? queue, int index});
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
  void dispose();
}

class AudioPlayerDataSourceImpl implements AudioPlayerDataSource {
  final AudioPlayer _player;
  final StreamController<PlayerStateEntity> _stateController;
  PlayerStateEntity _currentState = const PlayerStateEntity();

  AudioPlayerDataSourceImpl(this._player)
      : _stateController =
  StreamController<PlayerStateEntity>.broadcast() {
    _initListeners();
  }

  void _initListeners() {
    _player.playerStateStream.listen((state) {
      _updateState(_currentState.copyWith(status: _mapStatus(state)));
    });

    _player.positionStream.listen((position) {
      _updateState(_currentState.copyWith(position: position));
    });

    _player.durationStream.listen((duration) {
      if (duration != null) {
        _updateState(_currentState.copyWith(duration: duration));
      }
    });

    _player.currentIndexStream.listen((index) {
      if (index != null && _currentState.queue.isNotEmpty) {
        final song = index < _currentState.queue.length
            ? _currentState.queue[index]
            : _currentState.currentSong;
        _updateState(_currentState.copyWith(
          currentSong: song,
          currentIndex: index,
        ));
      }
    });
  }

  void _updateState(PlayerStateEntity newState) {
    _currentState = newState;
    if (!_stateController.isClosed) {
      _stateController.add(_currentState);
    }
  }

  PlayerStatus _mapStatus(PlayerState state) {
    if (state.processingState == ProcessingState.loading ||
        state.processingState == ProcessingState.buffering) {
      return PlayerStatus.loading;
    }
    if (state.playing) return PlayerStatus.playing;
    if (state.processingState == ProcessingState.completed) {
      return PlayerStatus.stopped;
    }
    return PlayerStatus.paused;
  }

  @override
  Stream<PlayerStateEntity> get stateStream => _stateController.stream;

  @override
  PlayerStateEntity get currentState => _currentState;

  @override
  Future<void> play(Song song, {List<Song>? queue, int index = 0}) async {
    try {
      final songList = queue ?? [song];
      _updateState(_currentState.copyWith(
        currentSong: song,
        queue: songList,
        currentIndex: index,
        status: PlayerStatus.loading,
      ));

      if (songList.length > 1) {
        final playlist = ConcatenatingAudioSource(
          children: songList
              .map((s) => AudioSource.uri(Uri.file(s.path)))
              .toList(),
        );
        await _player.setAudioSource(playlist, initialIndex: index);
      } else {
        await _player.setFilePath(song.path);
      }

      await _player.play();
    } catch (e) {
      _updateState(_currentState.copyWith(status: PlayerStatus.error));
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() async {
    await _player.stop();
    _updateState(const PlayerStateEntity());
  }

  @override
  Future<void> seekTo(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
    _updateState(_currentState.copyWith(volume: volume));
  }

  @override
  Future<void> setShuffle(bool enabled) async {
    await _player.setShuffleModeEnabled(enabled);
    _updateState(_currentState.copyWith(isShuffle: enabled));
  }

  @override
  Future<void> setRepeatMode(RepeatMode mode) async {
    final loopMode = switch (mode) {
      RepeatMode.none => LoopMode.off,
      RepeatMode.one => LoopMode.one,
      RepeatMode.all => LoopMode.all,
    };
    await _player.setLoopMode(loopMode);
    _updateState(_currentState.copyWith(repeatMode: mode));
  }

  @override
  Future<void> skipToIndex(int index) async {
    await _player.seek(Duration.zero, index: index);
    _updateState(_currentState.copyWith(currentIndex: index));
  }

  @override
  void dispose() {
    _stateController.close();
    _player.dispose();
  }
}
