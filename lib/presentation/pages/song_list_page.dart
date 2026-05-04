// lib/presentation/pages/song_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection_container.dart';
import '../../domain/entities/song.dart';
import '../bloc/player/player_bloc.dart';
import '../bloc/song_list/song_list_bloc.dart';
import '../widgets/mini_player_widget.dart';
import '../widgets/song_tile.dart';
import 'now_playing_page.dart';

class SongListPage extends StatelessWidget {
  const SongListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SongListBloc>()..add(const LoadSongsEvent()),
      child: const _SongListView(),
    );
  }
}

class _SongListView extends StatefulWidget {
  const _SongListView();

  @override
  State<_SongListView> createState() => _SongListViewState();
}

class _SongListViewState extends State<_SongListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          SafeArea(
            bottom: false, // ← pastki padding o'chiriladi
            child: Column(
              children: [
                _buildHeader(context, colorScheme),
                _buildSearchBar(context, colorScheme),
              ],
            ),
          ),
          Expanded(child: _buildSongList(context, colorScheme)),
          const MiniPlayerWidget(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mening',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.6),
                    ),
              ),
              Text(
                'Musiqalarim',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
              ),
            ],
          ),
          const Spacer(),
          BlocBuilder<SongListBloc, SongListState>(
            builder: (context, state) {
              if (state is SongListLoaded) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.songs.length} qo\'shiq',
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (q) => context.read<SongListBloc>().add(SearchSongsEvent(q)),
        decoration: InputDecoration(
          hintText: 'Qo\'shiq, artist qidirish...',
          prefixIcon:
              Icon(Icons.search_rounded, color: cs.onSurface.withOpacity(0.5)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    context
                        .read<SongListBloc>()
                        .add(const SearchSongsEvent(''));
                  },
                )
              : null,
          filled: true,
          fillColor: cs.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSongList(BuildContext context, ColorScheme cs) {
    return BlocBuilder<SongListBloc, SongListState>(
      builder: (context, state) {
        return switch (state) {
          SongListInitial() => const _EmptyState(
              icon: Icons.music_note_rounded,
              message: 'Musiqalarni yuklash uchun bosing',
            ),
          SongListLoading() => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: cs.primary),
                  const SizedBox(height: 16),
                  Text('Musiqa qidirilmoqda...',
                      style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
                ],
              ),
            ),
          SongListError(:final message) => _ErrorState(
              message: message,
              onRetry: () =>
                  context.read<SongListBloc>().add(const LoadSongsEvent()),
            ),
          SongListLoaded(:final filteredSongs) => filteredSongs.isEmpty
              ? const _EmptyState(
                  icon: Icons.search_off_rounded,
                  message: 'Hech narsa topilmadi',
                )
              : _SongListContent(songs: filteredSongs),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}

class _SongListContent extends StatelessWidget {
  final List<Song> songs;

  const _SongListContent({required this.songs});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerBlocState>(
      builder: (context, playerState) {
        final currentSong = playerState.playerState.currentSong;

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            final isPlaying = currentSong?.id == song.id;

            return SongTile(
              song: song,
              isPlaying: isPlaying,
              isCurrentlyPlaying:
                  isPlaying && playerState.playerState.isPlaying,
              onTap: () {
                context.read<PlayerBloc>().add(PlaySongEvent(
                      song: song,
                      queue: songs,
                      index: index,
                    ));
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NowPlayingPage(),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: cs.onSurface.withOpacity(0.3)),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(
                  color: cs.onSurface.withOpacity(0.5), fontSize: 16)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: cs.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface, fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Qayta urinish'),
            ),
          ],
        ),
      ),
    );
  }
}
