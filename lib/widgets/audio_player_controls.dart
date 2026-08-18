import 'package:flutter/material.dart';

import '../state/editor_state.dart';

class AudioPlayerControls extends StatelessWidget {
  final EditorState state;
  final String? trackTitle;

  const AudioPlayerControls({super.key, required this.state, this.trackTitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (trackTitle != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(
              trackTitle!,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(state.currentPosition),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (state.totalDuration != null)
                Text(
                  _formatDuration(state.totalDuration!),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          ),
        ),
        Slider(
          value: state.currentPosition.inMilliseconds.toDouble(),
          max: state.totalDuration?.inMilliseconds.toDouble() ?? 1.0,
          onChanged: (value) {
            state.seek(Duration(milliseconds: value.toInt()));
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.replay_10),
              onPressed: () => state.seekBackward(),
              tooltip: 'Seek backward',
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () => state.togglePlayPause(),
              tooltip: state.isPlaying ? 'Pause' : 'Play',
              iconSize: 48,
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.forward_10),
              onPressed: () => state.seekForward(),
              tooltip: 'Seek forward',
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
