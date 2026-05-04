import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/player_state_entity.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/usecases/get_all_songs.dart';

part 'player_event.dart';
part 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerBlocState> {
  final PlaySong _playSong;
  final PausePlayer _pausePlayer;
  final ResumePlayer _resumePlayer;
  final StopPlayer _stopPlayer;
  final SeekPlayer _seekPlayer;
  final SkipNext _skipNext;
  final SkipPrevious _skipPrevious;
  final SetVolume _setVolume;
  final ToggleShuffle _toggleShuffle;
  final SetRepeat _setRepeat;
  final GetPlayerStateStream _getPlayerStateStream;

  StreamSubscription<PlayerStateEntity>? _playerStateSubscription;

  PlayerBloc({
    required PlaySong playSong,
    required PausePlayer pausePlayer,
    required ResumePlayer resumePlayer,
    required StopPlayer stopPlayer,
    required SeekPlayer seekPlayer,
    required SkipNext skipNext,
    required SkipPrevious skipPrevious,
    required SetVolume setVolume,
    required ToggleShuffle toggleShuffle,
    required SetRepeat setRepeat,
    required GetPlayerStateStream getPlayerStateStream,
  })  : _playSong = playSong,
        _pausePlayer = pausePlayer,
        _resumePlayer = resumePlayer,
        _stopPlayer = stopPlayer,
        _seekPlayer = seekPlayer,
        _skipNext = skipNext,
        _skipPrevious = skipPrevious,
        _setVolume = setVolume,
        _toggleShuffle = toggleShuffle,
        _setRepeat = setRepeat,
        _getPlayerStateStream = getPlayerStateStream,
        super(const PlayerBlocState()) {
    on<PlaySongEvent>(_onPlay);
    on<PauseEvent>(_onPause);
    on<ResumeEvent>(_onResume);
    on<StopEvent>(_onStop);
    on<SkipNextEvent>(_onSkipNext);
    on<SkipPreviousEvent>(_onSkipPrevious);
    on<SeekEvent>(_onSeek);
    on<VolumeChangeEvent>(_onVolumeChange);
    on<ToggleShuffleEvent>(_onToggleShuffle);
    on<CycleRepeatModeEvent>(_onCycleRepeat);
    on<PlayerStateUpdatedEvent>(_onStateUpdated);

    _subscribeToPlayerState();
  }

  void _subscribeToPlayerState() {
    _playerStateSubscription = _getPlayerStateStream().listen(
      (playerState) => add(PlayerStateUpdatedEvent(playerState)),
    );
  }

  Future<void> _onPlay(PlaySongEvent event, Emitter<PlayerBlocState> emit) async {
    await _playSong(PlaySongParams(
      song: event.song,
      queue: event.queue,
      index: event.index,
    ));
  }

  Future<void> _onPause(PauseEvent event, Emitter<PlayerBlocState> emit) async {
    await _pausePlayer();
  }

  Future<void> _onResume(ResumeEvent event, Emitter<PlayerBlocState> emit) async {
    await _resumePlayer();
  }

  Future<void> _onStop(StopEvent event, Emitter<PlayerBlocState> emit) async {
    await _stopPlayer();
  }

  Future<void> _onSkipNext(SkipNextEvent event, Emitter<PlayerBlocState> emit) async {
    await _skipNext();
  }

  Future<void> _onSkipPrevious(SkipPreviousEvent event, Emitter<PlayerBlocState> emit) async {
    await _skipPrevious();
  }

  Future<void> _onSeek(SeekEvent event, Emitter<PlayerBlocState> emit) async {
    await _seekPlayer(event.position);
  }

  Future<void> _onVolumeChange(VolumeChangeEvent event, Emitter<PlayerBlocState> emit) async {
    await _setVolume(event.volume);
  }

  Future<void> _onToggleShuffle(ToggleShuffleEvent event, Emitter<PlayerBlocState> emit) async {
    final currentShuffle = state.playerState.isShuffle;
    await _toggleShuffle(!currentShuffle);
  }

  Future<void> _onCycleRepeat(CycleRepeatModeEvent event, Emitter<PlayerBlocState> emit) async {
    final next = switch (state.playerState.repeatMode) {
      RepeatMode.none => RepeatMode.all,
      RepeatMode.all => RepeatMode.one,
      RepeatMode.one => RepeatMode.none,
    };
    await _setRepeat(next);
  }

  void _onStateUpdated(PlayerStateUpdatedEvent event, Emitter<PlayerBlocState> emit) {
    emit(state.copyWith(playerState: event.playerState));
  }

  @override
  Future<void> close() {
    _playerStateSubscription?.cancel();
    return super.close();
  }
}
