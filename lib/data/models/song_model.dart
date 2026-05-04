import '../../domain/entities/song.dart';

/// Data Model — Domain Entity'ni kengaytiradi
class SongModel extends Song {
  const SongModel({
    required super.id,
    required super.title,
    required super.artist,
    required super.album,
    required super.path,
    required super.duration,
    super.albumId,
    super.albumArtUri,
  });

  Song toEntity() => Song(
    id: id,
    title: title,
    artist: artist,
    album: album,
    path: path,
    duration: duration,
    albumId: albumId,
    albumArtUri: albumArtUri,
  );

  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      id: map['id'] as int,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String,
      path: map['path'] as String,
      duration: map['duration'] as int,
      albumId: map['albumId'] as int?,
      albumArtUri: map['albumArtUri'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'path': path,
    'duration': duration,
    'albumId': albumId,
    'albumArtUri': albumArtUri,
  };
}
