// lib/domain/entities/song.dart
import 'package:equatable/equatable.dart';

/// Domain Entity — biznes logikasining markaziy ob'ekti
/// SOLID: Single Responsibility — faqat musiqa ma'lumotlarini saqlaydi
class Song extends Equatable {
  final int id;
  final String title;
  final String artist;
  final String album;
  final String path;
  final int duration; // milliseconds
  final int? albumId;
  final String? albumArtUri;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    required this.duration,
    this.albumId,
    this.albumArtUri,
  });

  /// Formatted duration: mm:ss
  String get formattedDuration {
    final minutes = (duration ~/ 1000) ~/ 60;
    final seconds = (duration ~/ 1000) % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [id, title, artist, album, path, duration];
}
