import 'package:flutter/material.dart';

import '../../state/editor_state.dart';
import '../../widgets/audio_player_controls.dart';
import '../../widgets/lyric_editor.dart';
import '../../widgets/sync_button.dart';
import '../../widgets/timestamp_editor.dart';
import '../../services/lrc_exporter.dart';
import '../../services/file_service.dart';

class EditorScreen extends StatefulWidget {
  final EditorState state;

  const EditorScreen({super.key, required this.state});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  bool _showTimestampEditor = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LyricSync Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note),
            onPressed: () {
              setState(() {
                _showTimestampEditor = !_showTimestampEditor;
              });
            },
            tooltip: 'Timestamp editor',
          ),
          PopupMenuButton<String>(
            onSelected: (choice) {
              switch (choice) {
                case 'export':
                  _exportLrc();
                  break;
                case 'save':
                  _saveProject();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'export', child: Text('Export LRC')),
              const PopupMenuItem(value: 'save', child: Text('Save project')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          AudioPlayerControls(
            state: widget.state,
            trackTitle: widget.state.project?.metadata.title,
          ),
          if (_showTimestampEditor) TimestampEditor(state: widget.state),
          Expanded(child: LyricEditor(state: widget.state)),
        ],
      ),
      floatingActionButton: SyncButton(state: widget.state),
    );
  }

  Future<void> _exportLrc() async {
    if (widget.state.project == null) return;

    try {
      final lrcContent = LrcExporter.export(widget.state.project!);
      final filename = _generateFilename();

      await FileService.shareLrcFile(lrcContent, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('LRC file shared successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to export: $e')));
      }
    }
  }

  Future<void> _saveProject() async {
    if (widget.state.project == null) return;

    try {
      final projectData = widget.state.project!.toJson();
      final filename = _generateProjectFilename();

      await FileService.saveProject(projectData, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save project: $e')));
      }
    }
  }

  String _generateFilename() {
    final title = widget.state.project?.metadata.title ?? 'lyrics';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${title}_$timestamp.lrc';
  }

  String _generateProjectFilename() {
    final title = widget.state.project?.metadata.title ?? 'project';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${title}_$timestamp.json';
  }
}
