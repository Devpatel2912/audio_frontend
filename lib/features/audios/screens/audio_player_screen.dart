import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/audio_player_bloc.dart';
import '../../../core/models/audio_model.dart';
import '../../../features/notes/bloc/note_bloc.dart';
import '../../../features/notes/screens/note_list_widget.dart';

class AudioPlayerScreen extends StatefulWidget {
  final AudioModel audio;

  const AudioPlayerScreen({super.key, required this.audio});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  @override
  void initState() {
    super.initState();
    // Audio is already loaded by the List Screen logic before navigation
    // So we don't need to fire LoadRequested here again unless we want to ensure it.
    // However, if we navigated here, the Bloc SHOULD contain it.
    // But if we came from MiniPlayer? The Bloc definitely has it.
    // If we came from ListScreen, we just fired it.
    
    // We DO need to load notes though.
    context.read<NoteBloc>().add(
          NoteLoadRequested(audioId: widget.audio.id),
        );
  }

  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.toInt());
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Minimize',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 28),
            onPressed: () {
              final audioPlayerBloc = context.read<AudioPlayerBloc>();
              final noteBloc = context.read<NoteBloc>();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: audioPlayerBloc),
                      BlocProvider.value(value: noteBloc),
                    ],
                    child: _NotesScreen(audioId: widget.audio.id),
                  ),
                ),
              );
            },
            tooltip: 'Notes',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
        ),
        child: SafeArea(
          child: BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
            builder: (context, state) {
              if (state is AudioPlayerLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AudioPlayerError) {
                return Center(child: Text(state.message));
              }

              if (state is AudioPlayerLoaded) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    children: [
                      const Spacer(),
                      // Album Art
                      Container(
                        width: MediaQuery.of(context).size.width * 0.75,
                        height: MediaQuery.of(context).size.width * 0.75,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.shadow.withOpacity(0.2),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.music_note_rounded,
                          size: MediaQuery.of(context).size.width * 0.35,
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                      const Spacer(),
                      // Title and Subtitle
                      Column(
                        children: [
                          Text(
                            widget.audio.title,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Audio Recording',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            onPressed: () {
                              context.read<AudioPlayerBloc>().add(
                                    AudioPlayerPreviousRequested(),
                                  );
                            },
                            icon: const Icon(Icons.skip_previous_rounded),
                            iconSize: 32,
                            color: Theme.of(context).colorScheme.onSurface,
                            tooltip: 'Previous',
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<AudioPlayerBloc>().add(
                                    AudioPlayerSkipBackwardRequested(),
                                  );
                            },
                            icon: const Icon(Icons.replay_10_rounded),
                            iconSize: 28,
                            color: Theme.of(context).colorScheme.onSurface,
                            tooltip: 'Rewind 10s',
                          ),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: () {
                                if (state.isPlaying) {
                                  context.read<AudioPlayerBloc>().add(
                                        AudioPlayerPauseRequested(),
                                      );
                                } else {
                                  context.read<AudioPlayerBloc>().add(
                                        AudioPlayerPlayRequested(),
                                      );
                                }
                              },
                              icon: Icon(
                                state.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              iconSize: 36,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<AudioPlayerBloc>().add(
                                    AudioPlayerSkipForwardRequested(),
                                  );
                            },
                            icon: const Icon(Icons.forward_10_rounded),
                            iconSize: 28,
                            color: Theme.of(context).colorScheme.onSurface,
                            tooltip: 'Forward 10s',
                          ),
                          IconButton(
                            onPressed: () {
                              context.read<AudioPlayerBloc>().add(
                                    AudioPlayerNextRequested(),
                                  );
                            },
                            icon: const Icon(Icons.skip_next_rounded),
                            iconSize: 32,
                            color: Theme.of(context).colorScheme.onSurface,
                            tooltip: 'Next',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Progress Slider (Below controls as requested)
                      Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                              activeTrackColor: Theme.of(context).colorScheme.primary,
                              inactiveTrackColor: Theme.of(context).colorScheme.surfaceVariant,
                            ),
                            child: Slider(
                              value: state.position.clamp(0.0, state.duration),
                              min: 0.0,
                              max: state.duration,
                              onChanged: (value) {
                                context.read<AudioPlayerBloc>().add(
                                      AudioPlayerSeekRequested(position: value),
                                    );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(state.position),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                                Text(
                                  _formatDuration(state.duration),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _NotesScreen extends StatelessWidget {
  final int audioId;

  const _NotesScreen({required this.audioId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: NoteListWidget(audioId: audioId),
    );
  }
}

