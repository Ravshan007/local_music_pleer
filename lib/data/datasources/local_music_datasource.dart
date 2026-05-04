import 'dart:io';
import 'package:audiotags/audiotags.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/error/failures.dart';
import '../models/song_model.dart';

/// SOLID: Interface Segregation
abstract class LocalMusicDataSource {
  Future<List<SongModel>> getAllSongs();
  Future<List<SongModel>> searchSongs(String query);
  Future<bool> requestPermission();
}

class LocalMusicDataSourceImpl implements LocalMusicDataSource {
  // Android MediaStore uchun standart musiqa papkalari
  static const List<String> _musicDirs = [
    '/storage/emulated/0/Music',
    '/storage/emulated/0/Download',
    '/storage/emulated/0/Downloads',
    '/storage/emulated/0/DCIM',
    // '/sdcard/...' — O'CHIRIB TASHLANG, bular symlink!
  ];

  static const List<String> _audioExtensions = [
    '.mp3', '.flac', '.ogg', '.m4a', '.aac', '.wav', '.opus',
  ];

  @override
  Future<bool> requestPermission() async {
    // Android 13+
    if (Platform.isAndroid) {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isDenied) {
        final result = await Permission.audio.request();
        if (result.isGranted) return true;
      } else if (audioStatus.isGranted) {
        return true;
      }

      // Android 12 va past
      final storageStatus = await Permission.storage.status;
      if (storageStatus.isDenied) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }
      return storageStatus.isGranted;
    }
    return true;
  }

  @override
  Future<List<SongModel>> getAllSongs() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) throw const PermissionFailure();

    final songs = <SongModel>[];
    final seen = <String>{};

    for (final dirPath in _musicDirs) {
      final dir = Directory(dirPath);
      if (!dir.existsSync()) continue;

      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final path = entity.path;
        if (seen.contains(path)) continue;

        final ext = _getExtension(path);
        if (!_audioExtensions.contains(ext)) continue;

        try {
          final song = await _buildSongModel(path, songs.length);
          if (song != null) {
            songs.add(song);
            seen.add(path);
          }
        } catch (_) {
          // Xato bo'lgan faylni o'tkazib yuboramiz
        }
      }
    }

    // Sarlavha bo'yicha saralash
    songs.sort((a, b) => a.title.compareTo(b.title));
    return songs;
  }

  Future<SongModel?> _buildSongModel(String path, int index) async {
    final file = File(path);
    final stat = await file.stat();

    // 10 sekunddan kam fayllarni o'tkazib yuboramiz (taxminiy 160kbps da ~200KB)
    if (stat.size < 200 * 1024) return null;

    String title = _fileNameWithoutExt(path);
    String artist = 'Noma\'lum artist';
    String album = 'Noma\'lum albom';
    int duration = 0;

    try {
      final tag = await AudioTags.read(path);
      if (tag != null) {
        if (tag.title?.isNotEmpty == true) title = tag.title!;
        if (tag.trackArtist?.isNotEmpty == true) artist = tag.trackArtist!;
        if (tag.album?.isNotEmpty == true) album = tag.album!;
        // audiotags duration ms da
        duration = tag.duration ?? 0;
      }
    } catch (_) {
      // tag o'qib bo'lmasa, fayl nomini ishlatamiz
    }

    // Yana ham 10s dan kam bo'lsa o'tkazib yuboramiz
    if (duration > 0 && duration < 10000) return null;

    return SongModel(
      id: index,
      title: title,
      artist: artist,
      album: album,
      path: path,
      duration: duration,
    );
  }

  String _getExtension(String path) {
    final lastDot = path.lastIndexOf('.');
    if (lastDot == -1) return '';
    return path.substring(lastDot).toLowerCase();
  }

  String _fileNameWithoutExt(String path) {
    final fileName = path.split('/').last;
    final lastDot = fileName.lastIndexOf('.');
    if (lastDot == -1) return fileName;
    return fileName.substring(0, lastDot);
  }

  @override
  Future<List<SongModel>> searchSongs(String query) async {
    if (query.isEmpty) return getAllSongs();
    final allSongs = await getAllSongs();
    final q = query.toLowerCase();
    return allSongs
        .where((s) =>
    s.title.toLowerCase().contains(q) ||
        s.artist.toLowerCase().contains(q) ||
        s.album.toLowerCase().contains(q))
        .toList();
  }
}
