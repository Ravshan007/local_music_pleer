// lib/domain/entities/player_state_entity.dart
import 'package:equatable/equatable.dart';
import 'song.dart';

enum RepeatMode { none, one, all }
enum PlayerStatus { idle, loading, playing, paused, stopped, error }

/// Player holati uchun domain entity
class PlayerStateEntity extends Equatable {
  final Song? currentSong;
  final PlayerStatus status;
  final Duration position;
  final Duration duration;
  final double volume;
  final bool isShuffle;
  final RepeatMode repeatMode;
  final List<Song> queue;
  final int currentIndex;

  const PlayerStateEntity({
    this.currentSong,
    this.status = PlayerStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.volume = 1.0,
    this.isShuffle = false,
    this.repeatMode = RepeatMode.none,
    this.queue = const [],
    this.currentIndex = 0,
  });

  bool get isPlaying => status == PlayerStatus.playing;
  bool get hasPrevious => currentIndex > 0;
  bool get hasNext => currentIndex < queue.length - 1;

  /// Progress 0.0 — 1.0
  double get progress {
    if (duration.inMilliseconds == 0) return 0.0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  PlayerStateEntity copyWith({
    Song? currentSong,
    PlayerStatus? status,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? isShuffle,
    RepeatMode? repeatMode,
    List<Song>? queue,
    int? currentIndex,
  }) {
    return PlayerStateEntity(
      currentSong: currentSong ?? this.currentSong,
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      volume: volume ?? this.volume,
      isShuffle: isShuffle ?? this.isShuffle,
      repeatMode: repeatMode ?? this.repeatMode,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  @override
  List<Object?> get props => [
        currentSong,
        status,
        position,
        duration,
        volume,
        isShuffle,
        repeatMode,
        currentIndex,
      ];
}
