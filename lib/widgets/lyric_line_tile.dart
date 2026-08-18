import 'package:flutter/material.dart';

import '../models/lyric_line.dart';

class LyricLineTile extends StatelessWidget {
  final LyricLine line;
  final int index;
  final bool isSelected;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;
  final Function(String)? onTextChanged;
  final Function(Duration?)? onTimestampChanged;

  const LyricLineTile({
    super.key,
    required this.line,
    required this.index,
    required this.isSelected,
    required this.isActive,
    required this.onTap,
    this.onDoubleTap,
    this.onTextChanged,
    this.onTimestampChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : isActive
            ? Theme.of(context).colorScheme.secondaryContainer
            : null,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  line.formattedTimestamp,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: line.timestamp != null
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  line.text.isEmpty ? '<empty>' : line.text,
                  style: TextStyle(
                    color: line.text.isEmpty
                        ? Theme.of(context).colorScheme.outline
                        : null,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (onTextChanged != null || onTimestampChanged != null)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (choice) {
                    switch (choice) {
                      case 'edit_text':
                        _showEditDialog(context, 'text');
                        break;
                      case 'edit_timestamp':
                        _showEditDialog(context, 'timestamp');
                        break;
                      case 'delete':
                        // Handle delete in parent
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    if (onTextChanged != null)
                      const PopupMenuItem(
                        value: 'edit_text',
                        child: Text('Edit text'),
                      ),
                    if (onTimestampChanged != null)
                      const PopupMenuItem(
                        value: 'edit_timestamp',
                        child: Text('Edit timestamp'),
                      ),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String field) {
    final controller = TextEditingController(
      text: field == 'text' ? line.text : line.formattedTimestamp,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(field == 'text' ? 'Edit lyric' : 'Edit timestamp'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: field == 'text' ? 'Enter lyric text' : 'mm:ss.xxx',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (field == 'text' && onTextChanged != null) {
                onTextChanged!(controller.text);
              } else if (field == 'timestamp' && onTimestampChanged != null) {
                final timestamp = _parseTimestamp(controller.text);
                onTimestampChanged!(timestamp);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Duration? _parseTimestamp(String text) {
    final parts = text.split(':');
    if (parts.length != 2) return null;

    final minutes = int.tryParse(parts[0]);
    final secondsParts = parts[1].split('.');
    final seconds = int.tryParse(secondsParts[0]);

    if (minutes == null || seconds == null) return null;

    int milliseconds = 0;
    if (secondsParts.length > 1) {
      final fractional = secondsParts[1].padRight(3, '0').substring(0, 3);
      milliseconds = int.tryParse(fractional) ?? 0;
    }

    return Duration(
      minutes: minutes,
      seconds: seconds,
      milliseconds: milliseconds,
    );
  }
}
