import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/player_state_entity.dart';
import '../bloc/player/player_bloc.dart';

class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerBlocState>(
      builder: (context, state) {
        final song = state.playerState.currentSong;
        if (song == null) {
          return const Scaffold(
            body: Center(child: Text("Hech qanday qo'shiq tanlanmagan")),
          );
        }
        return _NowPlayingView(state: state.playerState);
      },
    );
  }
}

class _NowPlayingView extends StatelessWidget {
  final PlayerStateEntity state;
  const _NowPlayingView({required this.state});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context, cs),
            Expanded(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.75,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(height: 25,),
                      _buildAlbumArt(cs),
                      SizedBox(height: 30,),
                      _buildSongInfo(context, cs),
                      SizedBox(height: 100),
                      _buildProgressBar(context, cs),
                      SizedBox(height: 50,),
                      _buildControls(context, cs),

                      _buildVolumeBar(context, cs),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'HOZIR IJRO ETILMOQDA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                ),
                if (state.queue.isNotEmpty)
                  Text(
                    '${state.currentIndex + 1} / ${state.queue.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: cs.primaryContainer,
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 5,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Center(
          child: Icon(
            Icons.music_note_rounded,
            size: 100,
            color: cs.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(BuildContext context, ColorScheme cs) {
    final song = state.currentSong!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              song.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              song.artist,
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, ColorScheme cs) {
    String fmt(Duration d) {
      final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape:
              const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape:
              const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: state.progress,
              onChanged: (v) {
                final pos = Duration(
                    milliseconds:
                    (v * state.duration.inMilliseconds).toInt());
                context.read<PlayerBloc>().add(SeekEvent(pos));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(fmt(state.position),
                    style: TextStyle(
                        color: cs.onSurface.withOpacity(0.6),
                        fontSize: 12)),
                Text(fmt(state.duration),
                    style: TextStyle(
                        color: cs.onSurface.withOpacity(0.6),
                        fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, ColorScheme cs) {
    final bloc = context.read<PlayerBloc>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Shuffle
          IconButton(
            icon: Icon(
              Icons.shuffle_rounded,
              color: state.isShuffle
                  ? cs.primary
                  : cs.onSurface.withOpacity(0.5),
            ),
            onPressed: () => bloc.add(const ToggleShuffleEvent()),
          ),

          // Previous
          IconButton(
            iconSize: 40,
            icon: Icon(Icons.skip_previous_rounded, color: cs.onSurface),
            onPressed: state.hasPrevious
                ? () => bloc.add(const SkipPreviousEvent())
                : null,
          ),

          // Play/Pause
          GestureDetector(
            onTap: () {
              if (state.isPlaying) {
                bloc.add(const PauseEvent());
              } else {
                bloc.add(const ResumeEvent());
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                state.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: cs.onPrimary,
                size: 40,
              ),
            ),
          ),

          // Next
          IconButton(
            iconSize: 40,
            icon: Icon(Icons.skip_next_rounded, color: cs.onSurface),
            onPressed:
            state.hasNext ? () => bloc.add(const SkipNextEvent()) : null,
          ),

          // Repeat
          IconButton(
            icon: Icon(
              state.repeatMode == RepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              color: state.repeatMode != RepeatMode.none
                  ? cs.primary
                  : cs.onSurface.withOpacity(0.5),
            ),
            onPressed: () => bloc.add(const CycleRepeatModeEvent()),
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeBar(BuildContext context, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Icon(Icons.volume_down_rounded,
              color: cs.onSurface.withOpacity(0.5)),
          Expanded(
            child: Slider(
              value: state.volume,
              onChanged: (v) =>
                  context.read<PlayerBloc>().add(VolumeChangeEvent(v)),
            ),
          ),
          Icon(Icons.volume_up_rounded,
              color: cs.onSurface.withOpacity(0.5)),
        ],
      ),
    );
  }
}
