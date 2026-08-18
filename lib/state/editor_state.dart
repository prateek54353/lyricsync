import 'package:flutter/foundation.dart';

import '../models/lyric_project.dart';
import '../services/audio_service.dart';

class EditorState extends ChangeNotifier {
  final AudioService _audioService = AudioService();

  LyricProject? _project;
  int _selectedLineIndex = -1;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration? _totalDuration;

  LyricProject? get project => _project;
  int get selectedLineIndex => _selectedLineIndex;
  bool get isPlaying => _isPlaying;
  Duration get currentPosition => _currentPosition;
  Duration? get totalDuration => _totalDuration;
  AudioService get audioService => _audioService;

  EditorState() {
    _audioService.positionStream.listen((position) {
      _currentPosition = position;
      notifyListeners();
    });

    _audioService.durationStream.listen((duration) {
      _totalDuration = duration;
      notifyListeners();
    });

    _audioService.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  Future<void> loadProject(LyricProject project) async {
    _project = project;
    _selectedLineIndex = -1;

    if (project.audioPath != null) {
      try {
        await _audioService.loadAudio(project.audioPath!);
      } catch (e) {
        rethrow;
      }
    }

    notifyListeners();
  }

  Future<void> loadAudio(String path) async {
    await _audioService.loadAudio(path);
    notifyListeners();
  }

  Future<void> play() async {
    await _audioService.play();
  }

  Future<void> pause() async {
    await _audioService.pause();
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  Future<void> seekBackward() async {
    await _audioService.seekBackward();
  }

  Future<void> seekForward() async {
    await _audioService.seekForward();
  }

  void selectLine(int index) {
    if (_project != null && index >= 0 && index < _project!.lines.length) {
      _selectedLineIndex = index;
      notifyListeners();
    }
  }

  void syncCurrentLine() {
    if (_project != null &&
        _selectedLineIndex >= 0 &&
        _selectedLineIndex < _project!.lines.length) {
      _project!.lines[_selectedLineIndex].timestamp = _currentPosition;

      if (_selectedLineIndex < _project!.lines.length - 1) {
        _selectedLineIndex++;
      }

      notifyListeners();
    }
  }

  void updateLineText(int index, String text) {
    if (_project != null && index >= 0 && index < _project!.lines.length) {
      _project!.lines[index].text = text;
      notifyListeners();
    }
  }

  void updateLineTimestamp(int index, Duration? timestamp) {
    if (_project != null && index >= 0 && index < _project!.lines.length) {
      _project!.lines[index].timestamp = timestamp;
      notifyListeners();
    }
  }

  void addLine(String text) {
    if (_project != null) {
      _project!.addLine(text);
      notifyListeners();
    }
  }

  void removeLine(int index) {
    if (_project != null && index >= 0 && index < _project!.lines.length) {
      _project!.removeLine(index);
      if (_selectedLineIndex >= _project!.lines.length) {
        _selectedLineIndex = _project!.lines.length - 1;
      }
      notifyListeners();
    }
  }

  void adjustTimestamp(int index, Duration adjustment) {
    if (_project != null && index >= 0 && index < _project!.lines.length) {
      final currentTimestamp = _project!.lines[index].timestamp;
      if (currentTimestamp != null) {
        final newTimestamp = currentTimestamp + adjustment;
        if (newTimestamp >= Duration.zero) {
          _project!.lines[index].timestamp = newTimestamp;
          notifyListeners();
        }
      }
    }
  }

  void applyGlobalOffset(Duration offset) {
    if (_project != null) {
      _project!.applyGlobalOffset(offset);
      notifyListeners();
    }
  }

  int getActiveLineIndex() {
    if (_project == null) return -1;

    for (int i = _project!.lines.length - 1; i >= 0; i--) {
      final timestamp = _project!.lines[i].timestamp;
      if (timestamp != null && timestamp <= _currentPosition) {
        return i;
      }
    }

    return -1;
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
