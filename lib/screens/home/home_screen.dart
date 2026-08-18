import 'package:flutter/material.dart';

import '../../state/editor_state.dart';
import '../../models/lyric_project.dart';
import '../../services/file_service.dart';
import '../../services/lrc_parser.dart';
import '../editor/editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EditorState _editorState = EditorState();
  List<Map<String, dynamic>> _recentProjects = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRecentProjects();
  }

  Future<void> _loadRecentProjects() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final projects = await FileService.getRecentProjects();
      setState(() {
        _recentProjects = projects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              _buildLogo(),
              const SizedBox(height: 48),
              _buildNewProjectButton(),
              const SizedBox(height: 16),
              _buildOpenLrcButton(),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              _buildRecentProjectsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Icon(
          Icons.music_note,
          size: 80,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'LyricSync',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'LRC Lyric Synchronization Editor',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildNewProjectButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _createNewProject,
      icon: const Icon(Icons.add),
      label: const Text('New Project'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildOpenLrcButton() {
    return OutlinedButton.icon(
      onPressed: _isLoading ? null : _openLrcFile,
      icon: const Icon(Icons.file_open),
      label: const Text('Open LRC'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildRecentProjectsSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Projects',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_recentProjects.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  'No recent projects',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _recentProjects.length,
                itemBuilder: (context, index) {
                  final project = _recentProjects[index];
                  return ListTile(
                    leading: const Icon(Icons.folder),
                    title: Text(
                      project['metadata']?['title'] ?? 'Untitled',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      project['metadata']?['artist'] ?? 'Unknown artist',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openRecentProject(project),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _createNewProject() async {
    try {
      final audioPath = await FileService.pickAudioFile();
      if (audioPath == null) {
        return;
      }

      final project = LyricProject(audioPath: audioPath);
      await _editorState.loadProject(project);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditorScreen(state: _editorState),
          ),
        ).then((_) {
          _loadRecentProjects();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to create project: $e')));
      }
    }
  }

  Future<void> _openLrcFile() async {
    try {
      final lrcPath = await FileService.pickLrcFile();
      if (lrcPath == null) return;

      final lrcContent = await FileService.readLrcFile(lrcPath);
      final project = LrcParser.parse(lrcContent);

      final audioPath = await FileService.pickAudioFile();
      if (audioPath != null) {
        project.audioPath = audioPath;
      }

      await _editorState.loadProject(project);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditorScreen(state: _editorState),
          ),
        ).then((_) {
          _loadRecentProjects();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to open LRC file: $e')));
      }
    }
  }

  Future<void> _openRecentProject(Map<String, dynamic> projectData) async {
    try {
      final project = LyricProject.fromJson(projectData);
      await _editorState.loadProject(project);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditorScreen(state: _editorState),
          ),
        ).then((_) {
          _loadRecentProjects();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to open project: $e')));
      }
    }
  }

  @override
  void dispose() {
    _editorState.dispose();
    super.dispose();
  }
}
