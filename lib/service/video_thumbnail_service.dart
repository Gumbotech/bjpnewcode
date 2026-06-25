import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class VideoThumbnailService {
  Future<String?> getThumbnailPath(String videoUrl) async {
    try {
      final hash = md5.convert(utf8.encode(videoUrl)).toString();
      final dir = await getTemporaryDirectory();
      final thumbDir = Directory('${dir.path}/video_thumbnails');
      if (!await thumbDir.exists()) {
        await thumbDir.create(recursive: true);
      }
      final thumbFile = File('${thumbDir.path}/$hash.png');
      if (await thumbFile.exists()) {
        return thumbFile.path;
      }
      return null;
    } catch (e) {
      debugPrint('VideoThumbnailService: $e');
      return null;
    }
  }

  Future<void> saveThumbnail(String videoUrl, Uint8List bytes) async {
    try {
      final hash = md5.convert(utf8.encode(videoUrl)).toString();
      final dir = await getTemporaryDirectory();
      final thumbDir = Directory('${dir.path}/video_thumbnails');
      if (!await thumbDir.exists()) {
        await thumbDir.create(recursive: true);
      }
      final thumbFile = File('${thumbDir.path}/$hash.png');
      await thumbFile.writeAsBytes(bytes);
    } catch (e) {
      debugPrint('VideoThumbnailService save: $e');
    }
  }
}
