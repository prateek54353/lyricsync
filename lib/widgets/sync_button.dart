import 'package:flutter/material.dart';

import '../state/editor_state.dart';

class SyncButton extends StatelessWidget {
  final EditorState state;

  const SyncButton({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isEnabled =
        state.selectedLineIndex >= 0 &&
        state.project != null &&
        state.selectedLineIndex < state.project!.lines.length;

    return FloatingActionButton.extended(
      onPressed: isEnabled ? () => state.syncCurrentLine() : null,
      icon: const Icon(Icons.sync),
      label: const Text('SYNC'),
      backgroundColor: isEnabled
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}
