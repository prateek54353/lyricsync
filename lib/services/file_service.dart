import 'dart:io';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class FileService {
  static Future<String?> pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final path = file.path;

        if (path != null) {
          return path;
        } else {
          return null;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick audio file: $e');
    }
  }

  static Future<String?> pickLrcFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['lrc'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        return result.files.single.path;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick LRC file: $e');
    }
  }

  static Future<String> readLrcFile(String path) async {
    try {
      final file = File(path);
      return await file.readAsString(encoding: utf8);
    } catch (e) {
      throw Exception('Failed to read LRC file: $e');
    }
  }

  static Future<String> saveLrcFile(String content, String filename) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/$filename';
      final file = File(path);
      await file.writeAsString(content, encoding: utf8);
      return path;
    } catch (e) {
      throw Exception('Failed to save LRC file: $e');
    }
  }

  static Future<void> shareLrcFile(String content, String filename) async {
    try {
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/$filename';
      final file = File(path);
      await file.writeAsString(content, encoding: utf8);

      await Share.shareXFiles([XFile(path)], text: 'Lyrics from LyricSync');
    } catch (e) {
      throw Exception('Failed to share LRC file: $e');
    }
  }

  static Future<String> saveProject(
    Map<String, dynamic> projectData,
    String filename,
  ) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final lyricsyncDir = Directory('${directory.path}/lyricsync');
      if (!await lyricsyncDir.exists()) {
        await lyricsyncDir.create(recursive: true);
      }

      final path = '${lyricsyncDir.path}/$filename';
      final file = File(path);
      await file.writeAsString(jsonEncode(projectData));
      return path;
    } catch (e) {
      throw Exception('Failed to save project: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getRecentProjects() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final lyricsyncDir = Directory('${directory.path}/lyricsync');

      if (!await lyricsyncDir.exists()) {
        return [];
      }

      final files = lyricsyncDir.listSync();
      final projects = <Map<String, dynamic>>[];

      for (final file in files) {
        if (file is File && file.path.endsWith('.json')) {
          try {
            final content = await file.readAsString();
            final data = jsonDecode(content) as Map<String, dynamic>;
            projects.add(data);
          } catch (e) {
            continue;
          }
        }
      }

      return projects;
    } catch (e) {
      throw Exception('Failed to get recent projects: $e');
    }
  }
}
