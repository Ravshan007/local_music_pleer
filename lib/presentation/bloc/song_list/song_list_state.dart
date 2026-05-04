part of 'song_list_bloc.dart';

abstract class SongListState extends Equatable {
  const SongListState();

  @override
  List<Object?> get props => [];
}

class SongListInitial extends SongListState {
  const SongListInitial();
}

class SongListLoading extends SongListState {
  const SongListLoading();
}

class SongListLoaded extends SongListState {
  final List<Song> songs;
  final List<Song> filteredSongs;
  final String searchQuery;

  const SongListLoaded({
    required this.songs,
    required this.filteredSongs,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [songs, filteredSongs, searchQuery];
}

class SongListError extends SongListState {
  final String message;
  const SongListError(this.message);

  @override
  List<Object?> get props => [message];
}
