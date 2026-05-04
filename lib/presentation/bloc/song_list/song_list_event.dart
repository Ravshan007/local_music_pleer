part of 'song_list_bloc.dart';

abstract class SongListEvent extends Equatable {
  const SongListEvent();

  @override
  List<Object?> get props => [];
}

class LoadSongsEvent extends SongListEvent {
  const LoadSongsEvent();
}

class SearchSongsEvent extends SongListEvent {
  final String query;
  const SearchSongsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class RefreshSongsEvent extends SongListEvent {
  const RefreshSongsEvent();
}
