import '../models/lyric_project.dart';

class LrcExporter {
  static String export(LyricProject project) {
    final buffer = StringBuffer();

    final metadataString = project.metadata.toLrcString();
    if (metadataString.isNotEmpty) {
      buffer.writeln(metadataString);
    }

    for (final line in project.lines) {
      if (line.timestamp != null) {
        buffer.writeln('${line.lrcTimestamp}${line.text}');
      }
    }

    return buffer.toString().trimRight();
  }
}
