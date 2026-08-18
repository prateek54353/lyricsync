import 'package:just_audio/just_audio.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  Duration get position => _player.position;
  Duration? get duration => _player.duration;
  bool get isPlaying => _player.playing;

  Future<void> loadAudio(String path) async {
    try {
      await _player.setFilePath(path);
    } catch (e) {
      throw Exception('Failed to load audio: $e');
    }
  }

  Future<void> play() async {
    try {
      await _player.play();
    } catch (e) {
      throw Exception('Failed to play audio: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      throw Exception('Failed to pause audio: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      throw Exception('Failed to stop audio: $e');
    }
  }

  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      throw Exception('Failed to seek audio: $e');
    }
  }

  Future<void> seekBackward({
    Duration step = const Duration(seconds: 5),
  }) async {
    final newPosition = position - step;
    if (newPosition >= Duration.zero) {
      await seek(newPosition);
    } else {
      await seek(Duration.zero);
    }
  }

  Future<void> seekForward({Duration step = const Duration(seconds: 5)}) async {
    final newPosition = position + step;
    if (duration != null && newPosition <= duration!) {
      await seek(newPosition);
    } else if (duration != null) {
      await seek(duration!);
    }
  }

  void dispose() {
    _player.dispose();
  }
}
