class LyricLine {
  String text;
  Duration? timestamp;

  LyricLine({required this.text, this.timestamp});

  String get formattedTimestamp {
    if (timestamp == null) return '--:--.---';

    final minutes = timestamp!.inMinutes;
    final seconds = timestamp!.inSeconds % 60;
    final milliseconds = timestamp!.inMilliseconds % 1000;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(3, '0')}';
  }

  String get lrcTimestamp {
    if (timestamp == null) return '';

    final minutes = timestamp!.inMinutes;
    final seconds = timestamp!.inSeconds % 60;
    final centiseconds = (timestamp!.inMilliseconds % 1000) ~/ 10;

    return '[${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${centiseconds.toString().padLeft(2, '0')}]';
  }

  LyricLine copyWith({String? text, Duration? timestamp}) {
    return LyricLine(
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'timestamp': timestamp?.inMilliseconds};
  }

  factory LyricLine.fromJson(Map<String, dynamic> json) {
    return LyricLine(
      text: json['text'] as String,
      timestamp: json['timestamp'] != null
          ? Duration(milliseconds: json['timestamp'] as int)
          : null,
    );
  }
}
