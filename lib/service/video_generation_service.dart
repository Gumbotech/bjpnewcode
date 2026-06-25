import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:media_scanner/media_scanner.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:bjpnew/locator/app.locator.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/services/permissions_service.dart';
import 'package:share_plus/share_plus.dart';

class VideoGenerationService {
  final permissionService = PermissionAccess();

  Future<File?> composeVideo({
    required String videoPath,
    required Uint8List contactStripBytes,
    Function(int? sessionId)? onSessionStarted,
    double? contactHeight,
    double? screenWidth,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      //Used .tga extension (Supports transparency!)
      final contactPath = '${tempDir.path}/contact_$timestamp.tga';
      final outputPath = '${tempDir.path}/output_$timestamp.mp4';

      //Decode the original PNG
      final img.Image? decodedImage = img.decodeImage(contactStripBytes);
      if (decodedImage == null) throw Exception("Failed to decode image");

      // TGA supports transparency and is natively supported by 'min' FFmpeg
      final tgaBytes = img.encodeTga(decodedImage);
      await File(contactPath).writeAsBytes(tgaBytes);

      final videoInfo = await getVideoDimensions(videoPath);
      final videoWidth = videoInfo['width']?.toDouble() ?? 720.0;
      final videoHeight = videoInfo['height']?.toDouble() ?? 1280.0;

      final contactWidth = decodedImage.width.toDouble();

      final dynamicScale = _calculateDynamicScale(
        videoWidth: videoWidth,
        contactWidth: contactWidth,
      );

      int bottomMargin = (videoHeight * 0.14).toInt();
      if (screenWidth != null && contactHeight != null) {
        double scale = videoWidth / screenWidth;
        bottomMargin = (contactHeight * scale).round();
      }

      final inputs = '-i "$videoPath" -i "$contactPath"';

      // Your exact filter logic (Transparency is preserved!)
      final filters = '[0:v]pad=iw:ih+$bottomMargin:0:0:color=black[bg];'
          '[1:v]scale=w=$dynamicScale*iw:h=$dynamicScale*ih[scaled_strip];'
          '[bg][scaled_strip]overlay=(W-w)/2:H-h';

      final command = '$inputs '
          '-filter_complex "$filters" '
          '-map 0:a? '
          '-c:v libx264 '
          '-preset ultrafast '
          '-crf 23 '
          '-pix_fmt yuv420p '
          '-c:a copy '
          '-movflags +faststart '
          '-y "$outputPath"';

      log("FFmpeg: $command");

      final completer = Completer<File?>();

      await FFmpegKit.executeAsync(
        command,
        (session) async {
          final returnCode = await session.getReturnCode();
          if (ReturnCode.isSuccess(returnCode)) {
            log("Generated: $outputPath");
            completer.complete(File(outputPath));
          } else {
            final logs = await session.getLogsAsString();
            log("FFmpeg Failed: $logs");
            completer.complete(null);
          }
        },
      ).then((session) => onSessionStarted?.call(session.getSessionId()?.toInt()));

      return completer.future;
    } catch (e) {
      log("Error in composeVideo: $e");
      rethrow;
    }
  }

  Future<File?> composeVideoWithAnimation({
    required String videoPath,
    required Uint8List contactStripBytes,
    Uint8List? animatedElementBytes,
    ElementAnimation? animConfig,
    Function(int? sessionId)? onSessionStarted,
    double? contactHeight,
    double? screenWidth,
  }) async {
    try {
      log("🚀 [Phase 2] Composing Video (TGA Min-GPL Mode)...");
      final tempDir = await getTemporaryDirectory();
      final String ts = DateTime.now().millisecondsSinceEpoch.toString();

      final videoInfo = await getVideoDimensions(videoPath);
      final double videoWidth = videoInfo['width']?.toDouble() ?? 640.0;
      final double videoHeight = videoInfo['height']?.toDouble() ?? 360.0;
      final outputPath = '${tempDir.path}/output_composed_$ts.mp4';

      // 1. Prepare Inputs
      List<String> inputs = ["-i '$videoPath'"];

      // --- Process Static Strip (PNG to TGA) ---
      final String staticPath = '${tempDir.path}/static_$ts.tga';
      final img.Image? decodedStatic = img.decodeImage(contactStripBytes);
      if (decodedStatic == null) {
        throw Exception("Failed to decode static image");
      }

      await File(staticPath).writeAsBytes(img.encodeTga(decodedStatic));
      inputs.add("-i '$staticPath'"); // Input Index 1

      // --- Process Animated Element (PNG to TGA) ---
      bool hasAnimation = animatedElementBytes != null && animConfig != null;
      String? animPath;
      if (hasAnimation) {
        animPath = '${tempDir.path}/element_$ts.tga';
        final img.Image? decodedAnim = img.decodeImage(animatedElementBytes);
        if (decodedAnim == null) {
          throw Exception("Failed to decode animated element");
        }
        await File(animPath).writeAsBytes(img.encodeTga(decodedAnim));
        inputs.add("-i '$animPath'"); // Input Index 2
      }

      // 2. Build Animation Expressions
      String xExpr = "0", yExpr = "0", enableExpr = "1";
      if (hasAnimation) {
        final dur = (animConfig.durationMs ?? 1000) / 1000.0;
        final del = (animConfig.delayMs ?? 0) / 1000.0;
        final easing = animConfig.easing?.toUpperCase() ?? 'EASE_OUT';

        double startX = (animConfig.offset?.fromX ?? 0).toDouble();
        double startY = (animConfig.offset?.fromY ?? 0).toDouble();

        if (animConfig.offset?.fromX == null &&
            animConfig.offset?.fromY == null) {
          final dir = animConfig.direction?.toUpperCase() ?? 'DOWN';
          if (dir == 'UP') {
            startY = -videoHeight;
          } else if (dir == 'DOWN') {
            startY = videoHeight;
          } else if (dir == 'LEFT') {
            startX = -videoWidth;
          } else if (dir == 'RIGHT') {
            startX = videoWidth;
          }
        }

        final progress = "clip((t-$del)/$dur,0,1)";
        String ease;
        switch (easing) {
          case 'EASE_IN':
            ease = "pow($progress,3)";
            break;
          case 'EASE_IN_OUT':
            ease = "-2*pow($progress,3)+3*pow($progress,2)";
            break;
          case 'LINEAR':
            ease = progress;
            break;
          default:
            ease = "1-pow(1-$progress,3)";
            break;
        }

        xExpr = "$startX*(1-($ease))";
        yExpr = "$startY*(1-($ease))";
        enableExpr = "gte(t,$del)";
      }

      // 3. Construct Dynamic Filter Complex
      // Note: We use [1:v] for static and [2:v] for anim because TGA preserves alpha
      String filterComplex = "";
      if (hasAnimation) {
        filterComplex = "-filter_complex \""
            "[1:v]scale=$videoWidth:$videoHeight[static_scaled];"
            "[2:v]scale=$videoWidth:-1[anim_scaled];"
            "[0:v][static_scaled]overlay=0:0[base];"
            "[base][anim_scaled]overlay=enable='$enableExpr':x='$xExpr':y='$yExpr'\"";
      } else {
        filterComplex = "-filter_complex \""
            "[1:v]scale=$videoWidth:$videoHeight[static_scaled];"
            "[0:v][static_scaled]overlay=0:0\"";
      }

      // 4. Run Command
      // Added -map 0:a? to preserve audio if present
      final String command = "${inputs.join(' ')} $filterComplex "
          "-map 0:a? -c:v libx264 -preset ultrafast -pix_fmt yuv420p -y '$outputPath'";

      log("🛠️ [FFmpeg] Command: $command");

      final session = await FFmpegKit.execute(command);
      onSessionStarted?.call(session.getSessionId()?.toInt());

      if (ReturnCode.isSuccess(await session.getReturnCode())) {
        log("✅ Video Generated Successfully");
        return File(outputPath);
      } else {
        final logs = await session.getAllLogsAsString();
        log("❌ FFmpeg Failed: $logs");
        return null;
      }
    } catch (e) {
      log("🚨 Critical Error: $e");
      return null;
    }
  }

  /// Extracts video dimensions using FFprobe.
  /// Handles rotation metadata (e.g. portrait video stored as landscape with 90deg flag).
  Future<Map<String, double>> getVideoDimensions(String videoPath) async {
    try {
      final session = await FFprobeKit.getMediaInformation(videoPath);
      final info = session.getMediaInformation();
      final streams = info?.getStreams();

      if (streams != null) {
        // Find the video stream
        final videoStream = streams.firstWhere(
          (s) => s.getAllProperties()?['codec_type'] == 'video',
          orElse: () => streams.first,
        );

        double width =
            double.tryParse(videoStream.getWidth().toString()) ?? 720;
        double height =
            double.tryParse(videoStream.getHeight().toString()) ?? 1280;

        // Handle Rotation Tags (Important for Portrait Videos)
        final tags = videoStream.getTags();
        if (tags != null && tags['rotate'] != null) {
          final int rotation = int.tryParse(tags['rotate'].toString()) ?? 0;
          if (rotation == 90 || rotation == 270) {
            // Swap dimensions
            return {'width': height, 'height': width};
          }
        }

        return {'width': width, 'height': height};
      }
    } catch (e) {
      log("Error getting video dimensions: $e");
    }
    // Fallback defaults
    return {'width': 720.0, 'height': 1280.0};
  }

  double _calculateDynamicScale({
    required double videoWidth,
    required double contactWidth,
  }) {
    final scale = videoWidth / contactWidth;
    return scale.clamp(0.1, 2.0);
  }

  Future<void> shareVideo(File videoFile, {String? text}) async {
    try {
      log("Sharing: ${videoFile.path}");
      if (!await videoFile.exists()) {
        log("File does not exist");
        return;
      }

      final fileSize = await videoFile.length();
      log("Share Video File size: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB");

      await Share.shareXFiles(
        [XFile(videoFile.path)],
        text: text ?? 'Check out this video!',
      );
    } catch (e) {
      log("Error sharing: $e");
      rethrow;
    }
  }

  static Future<String> getStorageDirectory() async {
    final Directory documentsDir = await getApplicationDocumentsDirectory();
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Download';
    } else {
      final downloadsDir = await getDownloadsDirectory();
      return downloadsDir?.path ?? documentsDir.path;
    }
  }

  Future<void> downloadVideo({
    required File videoFile,
    String prefix = 'premium_video',
  }) async {
    bool storagePermission = await permissionService.requestStoragePermission();
    if (!storagePermission) {
      throw Exception('Storage permission denied');
    }

    if (!await videoFile.exists()) {
      throw Exception('Video file does not exist');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '$prefix $timestamp.mp4';

    final dir = await getStorageDirectory();
    final filePath = '$dir/$fileName';

    // Copy the video file to the download directory
    final targetFile = File(filePath);
    await videoFile.copy(targetFile.path);

    MediaScanner.loadMedia(path: targetFile.path);
    await OpenFilex.open(targetFile.path);

    videoFile.delete();
  }
}
