
import 'dart:io';
import 'dart:typed_data';
 
import 'package:bjpnew/service/android_optimization.dart';
import 'package:bjpnew/service/memory_validation_service.dart';
import 'package:bjpnew/service/video_error_handling.dart';
 
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:path_provider/path_provider.dart';
 
import 'package:screenshot/screenshot.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
 
 

/// Video template types for different overlay positioning
enum VideoTemplateType {
  centeredTemplate,
  centeredBirthdayTemplate,
}

/// Video Processing Service following Stacked architecture patterns
/// Handles core video processing functionality including FFmpeg operations,
/// overlay processing, and file operations with proper async patterns
/// Includes Android 10 MediaCodec compatibility
class VideoProcessingService {

  // Error handling and memory validation services
  final VideoErrorHandlingService _errorHandlingService = VideoErrorHandlingService();
  final MemoryValidationService _memoryValidationService = MemoryValidationService();

static const MethodChannel _deviceChannel = MethodChannel('device_info');

  /// Get device capabilities for adaptive overlay positioning
  Future<DeviceCapabilities?> _getDeviceCapabilities() async {
    try {
      final deviceInfo = await _deviceChannel.invokeMethod<Map>('getDeviceInfo') ?? {};

      final totalMemory = (deviceInfo['totalMemory'] as int?) ?? 0;
      final availableMemory = (deviceInfo['availableMemory'] as int?) ?? 0;
      final isLowMemoryDevice = (deviceInfo['isLowMemory'] as bool?) ?? true;
      final screenWidth = (deviceInfo['screenWidth'] as int?) ?? 1080;
      final screenHeight = (deviceInfo['screenHeight'] as int?) ?? 1920;
      final density = (deviceInfo['density'] as double?) ?? 2.0;
      final densityDpi = (deviceInfo['densityDpi'] as int?) ?? 320;
      final aspectRatio = (deviceInfo['aspectRatio'] as double?) ?? 1.78;
      final androidVersion = (deviceInfo['androidVersion'] as int?) ?? 30;

      return DeviceCapabilities(
        totalMemoryMB: (totalMemory / (1024 * 1024)).round(),
        availableMemoryMB: (availableMemory / (1024 * 1024)).round(),
        cpuCores: Platform.numberOfProcessors,
        isLowMemoryDevice: isLowMemoryDevice,
        androidVersion: androidVersion,
        hasAndroid11Constraints: androidVersion >= 30,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        density: density,
        densityDpi: densityDpi,
        aspectRatio: aspectRatio,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessingService: Failed to get device capabilities: $e');
      }
      return null;
    }
  }
  
  /// Download a file from a URL with proper error handling and async patterns
  Future<File> downloadFile(String url, String fileName) async {
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      final File file = File('${dir.path}/$fileName');

      // Check if file already exists to avoid unnecessary downloads
      if (await file.exists()) {
        if (kDebugMode) {
          debugPrint('VideoProcessingService: File already exists: ${file.path}');
        }
        return file;
      }

      if (kDebugMode) {
        debugPrint('VideoProcessingService: Downloading $url');
      }

      // Use async HTTP request to prevent ANR
      final http.Response response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        if (kDebugMode) {
          debugPrint('VideoProcessingService: Downloaded $url to ${file.path}');
        }
        return file;
      } else {
        throw VideoProcessingException(
          'Failed to download file from $url: HTTP ${response.statusCode}',
          VideoProcessingErrorType.downloadError,
        );
      }
    } catch (e) {
      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'Download error: ${e.toString()}',
        VideoProcessingErrorType.downloadError,
      );
    }
  }

  /// Capture and save UI overlay with proper error handling
  Future<String> captureAndSaveOverlay({
    required ScreenshotController controller,
    required String identifier,
    required String overlayType,
  }) async {
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      final overlayPath = '${dir.path}/${overlayType}_overlay_$identifier.png';

      // Capture the overlay with high pixel ratio for quality
      final Uint8List? imageBytes = await controller.capture(pixelRatio: 3);
      
      if (imageBytes == null) {
        throw VideoProcessingException(
          'Failed to capture $overlayType overlay',
          VideoProcessingErrorType.overlayError,
        );
      }

      // Save overlay to file
      await File(overlayPath).writeAsBytes(imageBytes);
      
      if (kDebugMode) {
        debugPrint('VideoProcessingService: Saved $overlayType overlay to $overlayPath');
      }
      
      return overlayPath;
    } catch (e) {
      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'Overlay capture error: ${e.toString()}',
        VideoProcessingErrorType.overlayError,
      );
    }
  }

  /// Process video with UI overlay using FFmpeg
  Future<String> processVideoWithUIOverlay({
    required String videoPath,
    required String overlayPath,
    required String outputPath,
  }) async {
    final videoId = 'ui_overlay_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // Validate memory before processing
      final memoryValidation = await _memoryValidationService.validateMemoryForVideoProcessing(
        processingType: VideoProcessingType.overlay,
      );

      if (!memoryValidation.hasSufficientMemory) {
        await _errorHandlingService.handleMemoryError(
          videoId: videoId,
          availableMemoryMB: memoryValidation.availableMemoryMB,
          requiredMemoryMB: memoryValidation.requiredMemoryMB,
          recommendedAction: _getRecommendedActionText(memoryValidation.recommendedAction),
        );
        throw Exception(memoryValidation.errorMessage ?? 'Insufficient memory for video processing');
      }
      // Ensure output file doesn't exist to avoid conflicts
      await _ensureFileDeleted(outputPath);

      // Universal approach: Try hardware encoding first, fallback to software on any MediaCodec error
      if (kDebugMode) {
        debugPrint('VideoProcessingService: Attempting hardware encoding first (universal fallback enabled)');
      }

      try {
        // Try hardware acceleration first (works on most devices)
       // Get device capabilities for adaptive positioning
        final deviceCapabilities = await _getDeviceCapabilities();

        // Build device-aware hardware command
        String hardwareCommand;
        if (deviceCapabilities != null) {
          final scaleWidth = deviceCapabilities.overlayScaleFactor;
          final scaleHeight = deviceCapabilities.overlayHeightScaleFactor;
          final horizontalMargin = deviceCapabilities.overlayHorizontalMargin;
          final verticalMargin = deviceCapabilities.overlayVerticalMargin;

          // Calculate safe positioning to ensure nameplate is fully visible
          const minLeftMargin = 2; // Maximum 2 pixels left margin as requested
          final safeHorizontalMargin = horizontalMargin.clamp(minLeftMargin, horizontalMargin);

          hardwareCommand = '-y -i $videoPath -i $overlayPath '
              '-filter_complex "[1:v]scale=iw*$scaleWidth:ih*$scaleHeight[ovr];[0:v][ovr]overlay=\'max(main_w-overlay_w-$safeHorizontalMargin,$minLeftMargin)\':main_h-overlay_h" '
              '-c:a copy $outputPath';

          if (kDebugMode) {
            debugPrint('VideoProcessingService: Using device-aware hardware command - '
                'Scale: ${scaleWidth}x$scaleHeight, HorizontalMargin: $safeHorizontalMargin, VerticalPosition: bottom-aligned, MinLeft: $minLeftMargin');
          }
        } else {
          // Fallback to original command
          hardwareCommand = '-y -i $videoPath -i $overlayPath '
              '-filter_complex "[1:v]scale=iw*0.55:ih*0.65[ovr];[0:v][ovr]overlay=main_w-overlay_w-9:main_h-overlay_h-10" '
              '-c:a copy $outputPath';
        }


            

        if (kDebugMode) {
          debugPrint('VideoProcessingService: Executing hardware FFmpeg command: $hardwareCommand');
        }

        final session = await FFmpegKit.execute(hardwareCommand);
        final returnCode = await session.getReturnCode();

        if (ReturnCode.isSuccess(returnCode)) {
          if (kDebugMode) {
            debugPrint('VideoProcessingService: Hardware encoding successful');
          }
          return outputPath;
        }

        // Check for MediaCodec-specific errors (universal detection)
        final output = await session.getOutput();

        if (kDebugMode) {
          debugPrint('VideoProcessingService: Hardware encoding failed with code $returnCode');
          debugPrint('VideoProcessingService: FFmpeg output: $output');
        }

        // Universal MediaCodec error detection (works for all Android versions)
        if (output?.contains('MediaCodec configure failed') == true ||
            output?.contains('does not support color format') == true ||
            output?.contains('amediacodec') == true ||
            output?.contains('h264_mediacodec') == true ||
            output?.contains('OMX.') == true ||
            output?.contains('codec') == true && output?.contains('failed') == true) {

          if (kDebugMode) {
            debugPrint('VideoProcessingService: MediaCodec error detected, falling back to software encoding');
          }

          return await _processWithUniversalSoftwareFallback(videoPath, overlayPath, outputPath, videoId);
        }

        // If not a MediaCodec error, throw the original error
        throw VideoProcessingException(
          'Hardware encoding failed: FFmpeg error $returnCode',
          VideoProcessingErrorType.ffmpegError,
        );

      } catch (e) {
        if (kDebugMode) {
          debugPrint('VideoProcessingService: Hardware encoding exception, falling back to software: $e');
        }

        // Universal fallback on any hardware encoding exception
        return await _processWithUniversalSoftwareFallback(videoPath, overlayPath, outputPath, videoId);
      }
    } catch (e) {
      // Handle error with comprehensive error service
      await _errorHandlingService.handleProcessingError(
        videoId: videoId,
        errorMessage: e.toString(),
        shouldRetry: true,
      );

      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'Video processing error: ${e.toString()}',
        VideoProcessingErrorType.ffmpegError,
      );
    }
  }

  /// Process video with user photo overlay using FFmpeg
  Future<String> processVideoWithUserOverlay({
    required String inputVideoPath,
    required String userOverlayPath,
    required String outputPath,
    bool ? isCenteredImage 
  }) async {
    final videoId = 'user_overlay_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // Validate memory before processing
      final memoryValidation = await _memoryValidationService.validateMemoryForVideoProcessing(
        processingType: VideoProcessingType.overlay,
      );

      if (!memoryValidation.hasSufficientMemory) {
        await _errorHandlingService.handleMemoryError(
          videoId: videoId,
          availableMemoryMB: memoryValidation.availableMemoryMB,
          requiredMemoryMB: memoryValidation.requiredMemoryMB,
          recommendedAction: _getRecommendedActionText(memoryValidation.recommendedAction),
        );
        throw Exception(memoryValidation.errorMessage ?? 'Insufficient memory for video processing');
      }
      // Ensure output file doesn't exist to avoid conflicts
      await _ensureFileDeleted(outputPath);

      // Build FFmpeg command based on template type
      String ffmpegCommand = await _buildUserOverlayCommand(
        inputVideoPath,
        userOverlayPath,
        outputPath,
        isCenteredImage,
      );

      if (kDebugMode) {
        debugPrint('VideoProcessingService: Executing user overlay FFmpeg command: $ffmpegCommand');
      }

      // Execute FFmpeg command asynchronously
      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        final failStackTrace = await session.getFailStackTrace();
        
        if (kDebugMode) {
          debugPrint('VideoProcessingService: User overlay FFmpeg failed with code $returnCode');
          debugPrint('VideoProcessingService: FFmpeg output: $output');
          debugPrint('VideoProcessingService: FFmpeg error: $failStackTrace');
        }
        
        throw VideoProcessingException(
          'Failed to process video with user overlay: FFmpeg error $returnCode',
          VideoProcessingErrorType.ffmpegError,
        );
      }

      if (kDebugMode) {
        debugPrint('VideoProcessingService: Successfully processed video with user overlay');
      }

      return outputPath;
    } catch (e) {
      // Handle error with comprehensive error service
      await _errorHandlingService.handleProcessingError(
        videoId: videoId,
        errorMessage: e.toString(),
        shouldRetry: true,
      );

      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'User overlay processing error: ${e.toString()}',
        VideoProcessingErrorType.ffmpegError,
      );
    }
  }

  /// Share a processed video file
  Future<void> shareVideo(String videoPath, {String? message}) async {
    try {
      final file = File(videoPath);
      
      if (!await file.exists()) {
        throw VideoProcessingException(
          'Video file not found at $videoPath',
          VideoProcessingErrorType.fileNotFound,
        );
      }

      await Share.shareXFiles(
        [XFile(videoPath)],
        text: message ?? 'Check out this video!',
      );

      if (kDebugMode) {
        debugPrint('VideoProcessingService: Successfully shared video: $videoPath');
      }
    } catch (e) {
      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'Video sharing error: ${e.toString()}',
        VideoProcessingErrorType.sharingError,
      );
    }
  }

  /// Generate output paths for video processing
  Future<VideoProcessingPaths> generateProcessingPaths(String identifier) async {
    final Directory dir = await getApplicationDocumentsDirectory();
    
    return VideoProcessingPaths(
      videoPath: '${dir.path}/video_$identifier.mp4',
      uiOverlayPath: '${dir.path}/ui_overlay_$identifier.png',
      userOverlayPath: '${dir.path}/user_overlay_$identifier.png',
      processedVideoPath: '${dir.path}/processed_video_$identifier.mp4',
      finalVideoPath: '${dir.path}/final_video_$identifier.mp4',
    );
  }

  /// Build FFmpeg command for user overlay based on template type
  Future<String> _buildUserOverlayCommand(
    String inputPath,
    String overlayPath,
    String outputPath,
    bool ? isCentered
   
    ) async {
    // Get device capabilities for adaptive positioning
    final deviceCapabilities = await _getDeviceCapabilities();

    if (deviceCapabilities != null) {
      const userScaleFactor = 0.80; // Reduced from 0.85 to make user image smaller by ~5px

      switch (isCentered) {
        // case VideoTemplateType.centeredTemplate:
        //   return '-y -i $inputPath -i $overlayPath '
        //       '-filter_complex "[1:v]scale=iw*$userScaleFactor:ih*$userScaleFactor[ovr];[0:v][ovr]overlay=(main_w-overlay_w)/2:main_h-overlay_h" '
        //       '-c:a copy $outputPath';

        // case VideoTemplateType.centeredBirthdayTemplate:
        //   return '-y -i $inputPath -i $overlayPath '
        //       '-filter_complex "[1:v][0:v]scale2ref=w=main_w*0.6:h=main_h*0.6[ovr][ref];[ref][ovr]overlay=(main_w-overlay_w)/2:10" '
        //       '-c:a copy $outputPath';

        default:
          // Position user image at very bottom-right with minimal right margin (2px)
          const minRightMargin = 2; // Maximum 2 pixels right margin for user image

          return '-y -i $inputPath -i $overlayPath '
              '-filter_complex "[1:v]scale=iw*$userScaleFactor:ih*$userScaleFactor[ovr];[0:v][ovr]overlay=main_w-overlay_w-$minRightMargin:main_h-overlay_h" '
              '-c:a copy $outputPath';
      }
    }
    switch (isCentered) {
      case true:
        return '-y -i $inputPath -i $overlayPath '
            '-filter_complex "[1:v]scale=iw*0.65:ih*0.65[ovr];[0:v][ovr]overlay=(main_w-overlay_w)/2:main_h-overlay_h" '
            '-c:a copy $outputPath';
            
      // case VideoTemplateType.centeredBirthdayTemplate:
      //   return '-y -i $inputPath -i $overlayPath '
      //       '-filter_complex "[1:v][0:v]scale2ref=w=main_w*0.6:h=main_h*0.6[ovr][ref];[ref][ovr]overlay=(main_w-overlay_w)/2:10" '
      //       '-c:a copy $outputPath';
            
      default:
        return '-y -i $inputPath -i $overlayPath '
            '-filter_complex "[1:v]scale=iw*0.7:ih*0.7[ovr];[0:v][ovr]overlay=main_w-overlay_w-2:main_h-overlay_h" '
            '-c:a copy $outputPath';
    }
  }

  /// Ensure a file is deleted if it exists
  Future<void> _ensureFileDeleted(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        if (kDebugMode) {
          debugPrint('VideoProcessingService: Deleted existing file: $filePath');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessingService: Failed to delete file $filePath: $e');
      }
    }
  }

  /// Get recommended action text for memory validation
  String _getRecommendedActionText(MemoryRecommendedAction action) {
    switch (action) {
      case MemoryRecommendedAction.proceed:
        return 'You can proceed with video processing.';
      case MemoryRecommendedAction.closeAppsAndRetry:
        return 'Please close other apps and try again.';
      case MemoryRecommendedAction.restartAppAndRetry:
        return 'Please restart this app and try again.';
      case MemoryRecommendedAction.deviceNotSupported:
        return 'Your device may not have enough memory for this operation.';
    }
  }

  /// Universal software encoding fallback (works for all Android versions)
  Future<String> _processWithUniversalSoftwareFallback(String videoPath, String overlayPath, String outputPath, String videoId) async {
    try {
      // Ensure output file doesn't exist
      await _ensureFileDeleted(outputPath);

      // Build universal software encoding command (works on all Android versions)
      // Get device capabilities for adaptive positioning
      final deviceCapabilities = await _getDeviceCapabilities();

      // Build device-aware universal software encoding command
      String softwareCommand;
      if (deviceCapabilities != null) {
        final scaleWidth = deviceCapabilities.overlayScaleFactor;
        final scaleHeight = deviceCapabilities.overlayHeightScaleFactor;
        final horizontalMargin = deviceCapabilities.overlayHorizontalMargin;
        final verticalMargin = deviceCapabilities.overlayVerticalMargin;

        // Calculate safe positioning to ensure nameplate is fully visible
        const minLeftMargin = 2; // Maximum 2 pixels left margin as requested
        final safeHorizontalMargin = horizontalMargin.clamp(minLeftMargin, horizontalMargin);

        softwareCommand = '-y -i $videoPath -i $overlayPath '
            '-filter_complex "[1:v]scale=iw*$scaleWidth:ih*$scaleHeight[ovr];[0:v][ovr]overlay=\'max(main_w-overlay_w-$safeHorizontalMargin,$minLeftMargin)\':main_h-overlay_h" '
            '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';

        if (kDebugMode) {
          debugPrint('VideoProcessingService: Using device-aware software command - '
              'Scale: ${scaleWidth}x$scaleHeight, HorizontalMargin: $safeHorizontalMargin, VerticalPosition: bottom-aligned, MinLeft: $minLeftMargin');
        }
      } else {
        // Fallback to original command
        softwareCommand = '-y -i $videoPath -i $overlayPath '
            '-filter_complex "[1:v]scale=iw*0.55:ih*0.65[ovr];[0:v][ovr]overlay=main_w-overlay_w-9:main_h-overlay_h-10" '
            '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
      }


      if (kDebugMode) {
        debugPrint('VideoProcessingService: Executing universal software encoding: $softwareCommand');
      }

      // Execute software encoding command
      final session = await FFmpegKit.execute(softwareCommand);
      final returnCode = await session.getReturnCode();

      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();

        if (kDebugMode) {
          debugPrint('VideoProcessingService: Universal software encoding failed with code $returnCode');
          debugPrint('VideoProcessingService: FFmpeg output: $output');
        }

        throw VideoProcessingException(
          'Universal software encoding failed: FFmpeg error $returnCode',
          VideoProcessingErrorType.ffmpegError,
        );
      }

      if (kDebugMode) {
        debugPrint('VideoProcessingService: Successfully processed video with universal software encoding');
      }

      return outputPath;

    } catch (e) {
      // Handle error with comprehensive error service
      await _errorHandlingService.handleProcessingError(
        videoId: videoId,
        errorMessage: e.toString(),
        shouldRetry: false, // Don't retry software fallback
      );

      if (e is VideoProcessingException) rethrow;
      throw VideoProcessingException(
        'Universal software encoding error: ${e.toString()}',
        VideoProcessingErrorType.ffmpegError,
      );
    }
  }
}

/// Paths used during video processing
class VideoProcessingPaths {
  final String videoPath;
  final String uiOverlayPath;
  final String userOverlayPath;
  final String processedVideoPath;
  final String finalVideoPath;

  VideoProcessingPaths({
    required this.videoPath,
    required this.uiOverlayPath,
    required this.userOverlayPath,
    required this.processedVideoPath,
    required this.finalVideoPath,
  });
}

/// Custom exception for video processing errors
class VideoProcessingException implements Exception {
  final String message;
  final VideoProcessingErrorType errorType;

  VideoProcessingException(this.message, this.errorType);

  @override
  String toString() => 'VideoProcessingException: $message (Type: $errorType)';
}

/// Types of video processing errors for better error handling
enum VideoProcessingErrorType {
  downloadError,
  overlayError,
  ffmpegError,
  fileNotFound,
  sharingError,
  unknown,
}
