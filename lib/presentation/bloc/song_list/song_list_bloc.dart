import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../core/usecases/usecase.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/usecases/get_all_songs.dart';

part 'song_list_event.dart';
part 'song_list_state.dart';

class SongListBloc extends Bloc<SongListEvent, SongListState> {
  final GetAllSongs _getAllSongs;
  final SearchSongs _searchSongs;

  SongListBloc({
    required GetAllSongs getAllSongs,
    required SearchSongs searchSongs,
  })  : _getAllSongs = getAllSongs,
        _searchSongs = searchSongs,
        super(const SongListInitial()) {
    on<LoadSongsEvent>(_onLoadSongs);
    on<SearchSongsEvent>(_onSearchSongs);
    on<RefreshSongsEvent>(_onRefreshSongs);
  }

  Future<void> _onLoadSongs(
    LoadSongsEvent event,
    Emitter<SongListState> emit,
  ) async {
    emit(const SongListLoading());

    final result = await _getAllSongs(const NoParams());

    result.fold(
      (failure) => emit(SongListError(failure.message)),
      (songs) => emit(SongListLoaded(
        songs: songs,
        filteredSongs: songs,
      )),
    );
  }

  Future<void> _onSearchSongs(
    SearchSongsEvent event,
    Emitter<SongListState> emit,
  ) async {
    if (state is! SongListLoaded) return;
    final current = state as SongListLoaded;

    if (event.query.isEmpty) {
      emit(SongListLoaded(
        songs: current.songs,
        filteredSongs: current.songs,
        searchQuery: '',
      ));
      return;
    }

    final query = event.query.toLowerCase();
    final filtered = current.songs
        .where((s) =>
            s.title.toLowerCase().contains(query) ||
            s.artist.toLowerCase().contains(query))
        .toList();

    emit(SongListLoaded(
      songs: current.songs,
      filteredSongs: filtered,
      searchQuery: event.query,
    ));
  }

  Future<void> _onRefreshSongs(
    RefreshSongsEvent event,
    Emitter<SongListState> emit,
  ) async {
    add(const LoadSongsEvent());
  }
}
