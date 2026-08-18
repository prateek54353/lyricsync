import 'package:flutter/material.dart';

import '../state/editor_state.dart';
import 'lyric_line_tile.dart';

class LyricEditor extends StatelessWidget {
  final EditorState state;

  const LyricEditor({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.project == null) {
      return const Center(child: Text('No project loaded'));
    }

    final lines = state.project!.lines;
    final activeLineIndex = state.getActiveLineIndex();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: lines.length,
            itemBuilder: (context, index) {
              return LyricLineTile(
                line: lines[index],
                index: index,
                isSelected: state.selectedLineIndex == index,
                isActive: activeLineIndex == index,
                onTap: () => state.selectLine(index),
                onDoubleTap: () {
                  state.selectLine(index);
                  state.syncCurrentLine();
                },
                onTextChanged: (text) {
                  state.updateLineText(index, text);
                },
                onTimestampChanged: (timestamp) {
                  state.updateLineTimestamp(index, timestamp);
                },
              );
            },
          ),
        ),
        _buildAddLineButton(context),
      ],
    );
  }

  Widget _buildAddLineButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showAddLineDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add line'),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _showPasteLyricsDialog(context),
            icon: const Icon(Icons.paste),
            label: const Text('Paste'),
          ),
        ],
      ),
    );
  }

  void _showAddLineDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add lyric line'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter lyric text'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                state.addLine(controller.text);
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showPasteLyricsDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste lyrics'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste lyrics here (one line per line)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final lines = controller.text.split('\n');
              for (final line in lines) {
                final trimmedLine = line.trim();
                if (trimmedLine.isNotEmpty) {
                  state.addLine(trimmedLine);
                }
              }
              Navigator.pop(context);
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}
