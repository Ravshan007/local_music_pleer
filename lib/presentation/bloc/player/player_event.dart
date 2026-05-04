part of 'player_bloc.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlaySongEvent extends PlayerEvent {
  final Song song;
  final List<Song>? queue;
  final int index;

  const PlaySongEvent({
    required this.song,
    this.queue,
    this.index = 0,
  });

  @override
  List<Object?> get props => [song, queue, index];
}

class PauseEvent extends PlayerEvent {
  const PauseEvent();
}

class ResumeEvent extends PlayerEvent {
  const ResumeEvent();
}

class StopEvent extends PlayerEvent {
  const StopEvent();
}

class SkipNextEvent extends PlayerEvent {
  const SkipNextEvent();
}

class SkipPreviousEvent extends PlayerEvent {
  const SkipPreviousEvent();
}

class SeekEvent extends PlayerEvent {
  final Duration position;
  const SeekEvent(this.position);

  @override
  List<Object?> get props => [position];
}

class VolumeChangeEvent extends PlayerEvent {
  final double volume;
  const VolumeChangeEvent(this.volume);

  @override
  List<Object?> get props => [volume];
}

class ToggleShuffleEvent extends PlayerEvent {
  const ToggleShuffleEvent();
}

class CycleRepeatModeEvent extends PlayerEvent {
  const CycleRepeatModeEvent();
}

class PlayerStateUpdatedEvent extends PlayerEvent {
  final PlayerStateEntity playerState;
  const PlayerStateUpdatedEvent(this.playerState);

  @override
  List<Object?> get props => [playerState];
}
