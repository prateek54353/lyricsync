class LyricMetadata {
  String? title;
  String? artist;
  String? album;
  String? albumArtist;
  String? composer;
  String? creator;

  LyricMetadata({
    this.title,
    this.artist,
    this.album,
    this.albumArtist,
    this.composer,
    this.creator,
  });

  LyricMetadata copyWith({
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    String? composer,
    String? creator,
  }) {
    return LyricMetadata(
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      composer: composer ?? this.composer,
      creator: creator ?? this.creator,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'artist': artist,
      'album': album,
      'albumArtist': albumArtist,
      'composer': composer,
      'creator': creator,
    };
  }

  factory LyricMetadata.fromJson(Map<String, dynamic> json) {
    return LyricMetadata(
      title: json['title'] as String?,
      artist: json['artist'] as String?,
      album: json['album'] as String?,
      albumArtist: json['albumArtist'] as String?,
      composer: json['composer'] as String?,
      creator: json['creator'] as String?,
    );
  }

  String toLrcString() {
    final buffer = StringBuffer();

    if (title != null && title!.isNotEmpty) {
      buffer.writeln('[ti:$title]');
    }
    if (artist != null && artist!.isNotEmpty) {
      buffer.writeln('[ar:$artist]');
    }
    if (album != null && album!.isNotEmpty) {
      buffer.writeln('[al:$album]');
    }
    if (albumArtist != null && albumArtist!.isNotEmpty) {
      buffer.writeln('[au:$albumArtist]');
    }
    if (composer != null && composer!.isNotEmpty) {
      buffer.writeln('[au:$composer]');
    }
    if (creator != null && creator!.isNotEmpty) {
      buffer.writeln('[by:$creator]');
    }

    return buffer.toString();
  }
}
