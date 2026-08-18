import 'lyric_line.dart';
import 'lyric_metadata.dart';

class LyricProject {
  String? audioPath;
  LyricMetadata metadata;
  List<LyricLine> lines;
  DateTime lastModified;

  LyricProject({
    this.audioPath,
    LyricMetadata? metadata,
    List<LyricLine>? lines,
    DateTime? lastModified,
  }) : metadata = metadata ?? LyricMetadata(),
       lines = lines ?? [],
       lastModified = lastModified ?? DateTime.now();

  LyricProject copyWith({
    String? audioPath,
    LyricMetadata? metadata,
    List<LyricLine>? lines,
    DateTime? lastModified,
  }) {
    return LyricProject(
      audioPath: audioPath ?? this.audioPath,
      metadata: metadata ?? this.metadata.copyWith(),
      lines: lines ?? List.from(this.lines),
      lastModified: lastModified ?? this.lastModified,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'audioPath': audioPath,
      'metadata': metadata.toJson(),
      'lines': lines.map((line) => line.toJson()).toList(),
      'lastModified': lastModified.toIso8601String(),
    };
  }

  factory LyricProject.fromJson(Map<String, dynamic> json) {
    return LyricProject(
      audioPath: json['audioPath'] as String?,
      metadata: json['metadata'] != null
          ? LyricMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
          : LyricMetadata(),
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((line) => LyricLine.fromJson(line as Map<String, dynamic>))
              .toList() ??
          [],
      lastModified: json['lastModified'] != null
          ? DateTime.parse(json['lastModified'] as String)
          : DateTime.now(),
    );
  }

  void addLine(String text) {
    lines.add(LyricLine(text: text));
    lastModified = DateTime.now();
  }

  void removeLine(int index) {
    if (index >= 0 && index < lines.length) {
      lines.removeAt(index);
      lastModified = DateTime.now();
    }
  }

  void updateLine(int index, LyricLine line) {
    if (index >= 0 && index < lines.length) {
      lines[index] = line;
      lastModified = DateTime.now();
    }
  }

  void moveLine(int oldIndex, int newIndex) {
    if (oldIndex >= 0 &&
        oldIndex < lines.length &&
        newIndex >= 0 &&
        newIndex < lines.length) {
      final line = lines.removeAt(oldIndex);
      lines.insert(newIndex, line);
      lastModified = DateTime.now();
    }
  }

  void applyGlobalOffset(Duration offset) {
    for (final line in lines) {
      if (line.timestamp != null) {
        final newTimestamp = line.timestamp! + offset;
        if (newTimestamp >= Duration.zero) {
          line.timestamp = newTimestamp;
        }
      }
    }
    lastModified = DateTime.now();
  }
}
