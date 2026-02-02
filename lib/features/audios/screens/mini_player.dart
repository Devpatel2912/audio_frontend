import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../audios/bloc/audio_player_bloc.dart';
import '../../audios/screens/audio_player_screen.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
      buildWhen: (previous, current) {
        // Rebuild only if we switch between loaded/not loaded or audio changes
        if (current is AudioPlayerLoaded && previous is! AudioPlayerLoaded) return true;
        if (previous is AudioPlayerLoaded && current is! AudioPlayerLoaded) return true;
        if (previous is AudioPlayerLoaded && current is AudioPlayerLoaded) {
          return previous.audio.id != current.audio.id || 
                 previous.isPlaying != current.isPlaying;
        }
        return false;
      },
      builder: (context, state) {
        if (state is AudioPlayerLoaded) {
          final audio = state.audio;
          return Dismissible(
            key: const Key('mini_player'),
            direction: DismissDirection.horizontal,
            background: Container(
              color: Colors.transparent, // Swipe works but invisible background? Or nice red?
               // Actually user usually likes transparent or just disappear. 
               // But standard is red.
               // Let's make it null (default transparency) or subtle?
               // User said "remove", so red delete icon is appropriate.
              alignment: Alignment.center,
               // Actually let's just leave it default (transparent) if user didn't ask for style.
               // BUT debugging: if it's transparent, user might not know how far to swipe.
            ),
            onDismissed: (direction) {
              context.read<AudioPlayerBloc>().add(AudioPlayerStopRequested());
            },
            child: GestureDetector(
              onTap: () {
                Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(
                    builder: (context) => AudioPlayerScreen(audio: audio),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.inverseSurface,
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.music_note_rounded,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    audio.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onInverseSurface,
                        ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Theme.of(context).colorScheme.onInverseSurface,
                        ),
                        onPressed: () {
                          if (state.isPlaying) {
                            context.read<AudioPlayerBloc>().add(AudioPlayerPauseRequested());
                          } else {
                            context.read<AudioPlayerBloc>().add(AudioPlayerPlayRequested());
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
