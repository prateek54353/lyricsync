import '../models/lyric_line.dart';
import '../models/lyric_metadata.dart';
import '../models/lyric_project.dart';

class LrcParser {
  static LyricProject parse(String content) {
    final metadata = LyricMetadata();
    final lines = <LyricLine>[];

    final linesList = content.split('\n');

    for (final line in linesList) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) continue;

      if (trimmedLine.startsWith('[') && trimmedLine.endsWith(']')) {
        final tagContent = trimmedLine.substring(1, trimmedLine.length - 1);

        if (tagContent.contains(':')) {
          final parts = tagContent.split(':');
          if (parts.length >= 2) {
            final tag = parts[0].toLowerCase();
            final value = parts.sublist(1).join(':').trim();

            switch (tag) {
              case 'ti':
                metadata.title = value;
                break;
              case 'ar':
                metadata.artist = value;
                break;
              case 'al':
                metadata.album = value;
                break;
              case 'au':
                metadata.albumArtist ??= value;
                if (metadata.albumArtist != null) {
                  metadata.composer ??= value;
                }
                break;
              case 'by':
                metadata.creator = value;
                break;
            }
          }
        } else if (_isTimestamp(tagContent)) {
          final timestamp = _parseTimestamp(tagContent);
          final lyricText = trimmedLine
              .substring(trimmedLine.indexOf(']') + 1)
              .trim();

          if (lyricText.isNotEmpty) {
            lines.add(LyricLine(text: lyricText, timestamp: timestamp));
          }
        }
      }
    }

    return LyricProject(metadata: metadata, lines: lines);
  }

  static bool _isTimestamp(String content) {
    final timestampRegex = RegExp(r'^\d{1,2}:\d{2}(?:\.\d{1,3})?$');
    return timestampRegex.hasMatch(content);
  }

  static Duration _parseTimestamp(String timestamp) {
    final parts = timestamp.split(':');
    if (parts.length != 2) return Duration.zero;

    final minutes = int.tryParse(parts[0]) ?? 0;
    final secondsParts = parts[1].split('.');
    final seconds = int.tryParse(secondsParts[0]) ?? 0;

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
