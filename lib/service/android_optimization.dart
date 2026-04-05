
import 'dart:async';
import 'dart:io';
 
import 'package:bjpnew/service/video_processer_servvice.dart';
 
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
 

/// Android Optimized Video Processor
/// Handles video processing across Android versions (10-15) with MediaCodec fallback
/// Specifically addresses Android 10 MediaCodec issues while maintaining compatibility
class AndroidOptimizedVideoProcessor {

  // Device capability detection
  static const MethodChannel _deviceChannel = MethodChannel('device_info');

  // Processing state management
  bool _isProcessing = false;
  Timer? _processingTimeout;
  Completer<String>? _processingCompleter;

  // Memory management
  final List<Uint8List> _memoryBuffers = [];

  /// Process video with Android version-specific optimizations
  /// Handles Android 10 MediaCodec issues while maintaining compatibility with Android 11-15
  Future<String> processVideoOptimized({
    required String videoUrl,
    required ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
   
    Duration? timeout,
    bool ?isCenteredImage 
    // VideoTemplateType? videoTemplateType,
  }) async {
     if (kDebugMode) {
      debugPrint('AndroidOptimizedVideoProcessor: Starting video processing for: $videoUrl');
    }

    if (_isProcessing) {
      throw Exception('Video processing already in progress');
    }

    _isProcessing = true;
    _processingCompleter = Completer<String>();

    try {
      // Step 1: Device capability assessment
      onProcessingStep?.call("Checking device capabilities...");
      final deviceCapabilities = await _assessDeviceCapabilities();

      // Step 2: Memory pre-allocation and cleanup (universal approach)
      onProcessingStep?.call("Optimizing memory...");
      await _prepareUniversalMemoryForProcessing(deviceCapabilities);

      // Step 3: Universal processing with automatic MediaCodec fallback
      onProcessingStep?.call("Processing with universal MediaCodec compatibility...");
      String result = await _processWithUniversalCompatibility(
        videoUrl, uiController, userPhotoController, onProcessingStep,  isCenteredImage, deviceCapabilities  
      );

      _processingCompleter?.complete(result);
      return result;

    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Error during processing: $e');
      }
      _processingCompleter?.completeError(e);
      rethrow;
    } finally {
      _cleanup();
    }
  }
  
  /// Assess device capabilities for Android 11 optimization
  Future<DeviceCapabilities> _assessDeviceCapabilities() async {
    try {
        if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Starting device capabilities assessment...');
      }

      // Get comprehensive device information including screen dimensions
      final deviceInfo = await _deviceChannel.invokeMethod<Map>('getDeviceInfo') ?? {};

      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Raw device info: $deviceInfo');
      }

      // Extract memory information
      final totalMemory = (deviceInfo['totalMemory'] as int?) ?? 0;
      final availableMemory = (deviceInfo['availableMemory'] as int?) ?? 0;
      final isLowMemoryDevice = (deviceInfo['isLowMemory'] as bool?) ?? true;

      // Extract screen information
      final screenWidth = (deviceInfo['screenWidth'] as int?) ?? 1080;
      final screenHeight = (deviceInfo['screenHeight'] as int?) ?? 1920;
      final density = (deviceInfo['density'] as double?) ?? 2.0;
      final densityDpi = (deviceInfo['densityDpi'] as int?) ?? 320;
      final aspectRatio = (deviceInfo['aspectRatio'] as double?) ?? 1.78;
      // // Get memory information
      // final totalMemory = await _deviceChannel.invokeMethod<int>('getTotalMemory') ?? 0;
      // final availableMemory = await _deviceChannel.invokeMethod<int>('getAvailableMemory') ?? 0;
      // final isLowMemoryDevice = await _deviceChannel.invokeMethod<bool>('isLowMemoryDevice') ?? true;
      
      // Get CPU information
      final cpuCores = Platform.numberOfProcessors;
      
      // Determine Android version specific constraints
       final androidVersion = (deviceInfo['androidVersion'] as int?) ?? 30;
      final hasAndroid11Constraints = androidVersion >= 30; // Android 11 is API 30

      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Device capabilities - '
            'Screen: ${screenWidth}x$screenHeight, Density: $density, '
            'AspectRatio: $aspectRatio, Memory: ${(totalMemory / (1024 * 1024)).round()}MB');
      }
      
      return DeviceCapabilities(
        totalMemoryMB: (totalMemory / (1024 * 1024)).round(),
        availableMemoryMB: (availableMemory / (1024 * 1024)).round(),
        cpuCores: cpuCores,
        isLowMemoryDevice: isLowMemoryDevice,
        androidVersion: androidVersion,
        hasAndroid11Constraints: hasAndroid11Constraints,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        density: density,
        densityDpi: densityDpi,
        aspectRatio: aspectRatio,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Error assessing capabilities: $e');
      }
      // Return conservative fallback
      return DeviceCapabilities(
        totalMemoryMB: 2048,
        availableMemoryMB: 1024,
        cpuCores: 4,
        isLowMemoryDevice: true,
        androidVersion: 30,
        hasAndroid11Constraints: true,
         screenWidth: 1080,
        screenHeight: 1920,
        density: 2.0,
        densityDpi: 320,
        aspectRatio: 1.78,
      );
    }
  }
  
  /// Get Android version
  Future<int> _getAndroidVersion() async {
    try {
      return await _deviceChannel.invokeMethod<int>('getAndroidVersion') ?? 30;
    } catch (e) {
      return 30; // Default to Android 11
    }
  }
  
  /// Universal memory preparation (works for all Android versions)
  Future<void> _prepareUniversalMemoryForProcessing(DeviceCapabilities capabilities) async {
    // Clear existing buffers
    _memoryBuffers.clear();

    // Force garbage collection on all devices (universal approach)
    try {
      // Use native method channel to force GC
      await _deviceChannel.invokeMethod('forceGarbageCollection');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Failed to force GC: $e');
      }
    }

    // Additional delay for memory cleanup
    await Future.delayed(Duration(milliseconds: 200));

    // Universal conservative buffer allocation (8MB for all Android versions)
    final bufferSize = 8 * 1024 * 1024; // 8MB conservative approach for all versions

    // Only allocate buffer if we have sufficient memory
    if (capabilities.availableMemoryMB > (bufferSize / (1024 * 1024)) + 500) {
      try {
        _memoryBuffers.add(Uint8List(bufferSize));
        if (kDebugMode) {
          debugPrint('AndroidOptimizedVideoProcessor: Allocated universal ${bufferSize / (1024 * 1024)}MB buffer');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AndroidOptimizedVideoProcessor: Failed to allocate universal buffer: $e');
        }
      }
    }
  }
  
  /// Universal processing with automatic MediaCodec fallback
  Future<String> _processWithUniversalCompatibility(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    bool ? isCenteredImage ,
   
    DeviceCapabilities capabilities,
  ) async {
    try {
      onProcessingStep?.call("Starting universal video processing...");

      // Download video first
      final Directory dir = await getApplicationDocumentsDirectory();
      final videoPath = await _downloadVideo(videoUrl, dir);

      // Capture overlays
      final uiOverlayPath = await _captureOverlay(uiController, dir, 'ui');
      String? userOverlayPath;
      if (userPhotoController != null) {
        userOverlayPath = await _captureOverlay(userPhotoController, dir, 'user');
      }

      // Process with universal software encoding (works on all Android versions)
      final outputPath = '${dir.path}/processed_video_${DateTime.now().millisecondsSinceEpoch}.mp4';

      return await _processVideoWithUniversalEncoding(
        videoPath: videoPath,
        uiOverlayPath: uiOverlayPath,
        userOverlayPath: userOverlayPath,
        outputPath: outputPath,
         isCenteredImage: isCenteredImage,
        onProcessingStep: onProcessingStep,
        deviceCapabilities: capabilities,
        
      );

    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Universal processing failed: $e');
      }
      rethrow;
    }
  }
  
  /// Process in isolate with optimization
  Future<String> _processInIsolateOptimized(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    DeviceCapabilities capabilities, 
  ) async {
    onProcessingStep?.call("Starting optimized processing...");
    
    // Use existing video processor service with optimizations
    final videoProcessor = VideoProcessorService();
    
    return await videoProcessor.processVideoWithOverlay(
      videoUrl: videoUrl,
      uiController: uiController,
      userPhotoController: userPhotoController,
      onProcessingStep: onProcessingStep, 
      deviceCapabilities: capabilities,
    );
  }
  
  /// Process in chunks for memory efficiency
  Future<String> _processInChunks(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    DeviceCapabilities capabilities, 
  ) async {
    onProcessingStep?.call("Processing in memory-efficient chunks...");
    
    // Implement chunked processing logic here
    // This would break video processing into smaller memory chunks
    
    // For now, delegate to standard processor with memory monitoring
    final videoProcessor = VideoProcessorService();
    
    return await videoProcessor.processVideoWithOverlay(
      videoUrl: videoUrl,
      uiController: uiController,
      userPhotoController: userPhotoController,
      onProcessingStep: onProcessingStep, 
      
    );
  }
  
  /// Process in low memory mode
  Future<String> _processLowMemoryMode(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    DeviceCapabilities capabilities,
 
  ) async {
    onProcessingStep?.call("Processing in low memory mode...");
    
    // Implement aggressive memory optimization
    // This would use minimal memory footprint processing
    
    final videoProcessor = VideoProcessorService();
    
    return await videoProcessor.processVideoWithOverlay(
      videoUrl: videoUrl,
      uiController: uiController,
      userPhotoController: userPhotoController,
      onProcessingStep: onProcessingStep, 
    );
  }
  
  /// Process with Android 10 MediaCodec compatibility
  Future<String> _processWithAndroid10Compatibility(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    
  ) async {
    onProcessingStep?.call("Processing with Android 10 compatibility...");

    try {
      // Download video first
      final Directory dir = await getApplicationDocumentsDirectory();
      final videoPath = await _downloadVideo(videoUrl, dir);

      // Capture overlays
      final uiOverlayPath = await _captureOverlay(uiController, dir, 'ui');
      String? userOverlayPath;
      if (userPhotoController != null) {
        userOverlayPath = await _captureOverlay(userPhotoController, dir, 'user');
      }

      // Process with software encoding (Android 10 safe)
      final outputPath = '${dir.path}/processed_video_${DateTime.now().millisecondsSinceEpoch}.mp4';

      return await _processVideoWithUniversalEncoding(
        videoPath: videoPath,
        uiOverlayPath: uiOverlayPath,
        userOverlayPath: userOverlayPath,
        outputPath: outputPath,
        
        onProcessingStep: onProcessingStep,
      );

    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Android 10 processing failed: $e');
      }
      rethrow;
    }
  }

  /// Fallback processing mode
  Future<String> _processFallbackMode(
    String videoUrl,
    ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    Function(String)? onProcessingStep,
    
  ) async {
    onProcessingStep?.call("Using fallback processing...");

    final videoProcessor = VideoProcessorService();

    return await videoProcessor.processVideoWithOverlay(
      videoUrl: videoUrl,
      uiController: uiController,
      userPhotoController: userPhotoController,
      onProcessingStep: onProcessingStep,
      
    );
  }
  
  /// Download video from URL
  Future<String> _downloadVideo(String videoUrl, Directory dir) async {
    try {
      final response = await HttpClient().getUrl(Uri.parse(videoUrl));
      final httpResponse = await response.close();

      final videoPath = '${dir.path}/temp_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final file = File(videoPath);

      await httpResponse.pipe(file.openWrite());

      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Downloaded video to $videoPath');
      }

      return videoPath;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Failed to download video: $e');
      }
      rethrow;
    }
  }

  /// Capture overlay from screenshot controller
  Future<String> _captureOverlay(ScreenshotController controller, Directory dir, String type) async {
    try {
      final overlayPath = '${dir.path}/${type}_overlay_${DateTime.now().millisecondsSinceEpoch}.png';

      final Uint8List? imageBytes = await controller.capture(pixelRatio: 3.0);
      if (imageBytes == null) {
        throw Exception('Failed to capture $type overlay');
      }

      await File(overlayPath).writeAsBytes(imageBytes);

      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Captured $type overlay to $overlayPath');
      }

      return overlayPath;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Failed to capture $type overlay: $e');
      }
      rethrow;
    }
  }

  /// Process video with universal encoding (works on all Android versions)
  Future<String> _processVideoWithUniversalEncoding({
    required String videoPath,
    required String uiOverlayPath,
    String? userOverlayPath,
    required String outputPath,
   bool? isCenteredImage,
    // VideoTemplateType? templateType,
    Function(String)? onProcessingStep,
    DeviceCapabilities? deviceCapabilities,
  }) async {
    try {
      onProcessingStep?.call("Processing with universal encoding...");

      // First apply UI overlay with universal software encoding
      final tempOutputPath = '${outputPath}_temp.mp4';
      await _ensureFileDeleted(tempOutputPath);

      final uiCommand = _buildUniversalFFmpegCommand(videoPath, uiOverlayPath, tempOutputPath,deviceCapabilities);

      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Executing universal UI overlay command: $uiCommand');
      }

      final uiSession = await FFmpegKit.execute(uiCommand);
      final uiReturnCode = await uiSession.getReturnCode();

      if (!ReturnCode.isSuccess(uiReturnCode)) {
        final output = await uiSession.getOutput();
        if (kDebugMode) {
          debugPrint('AndroidOptimizedVideoProcessor: Universal UI overlay failed: $output');
        }
        throw Exception('Universal UI overlay processing failed: $uiReturnCode');
      }

      // Apply user overlay if provided
      String finalOutputPath = tempOutputPath;
      if (userOverlayPath != null) {
        onProcessingStep?.call("Adding user photo...");

        await _ensureFileDeleted(outputPath);
        final userCommand = _buildUniversalUserOverlayCommand(tempOutputPath, userOverlayPath, outputPath , isCenteredImage, deviceCapabilities );

        if (kDebugMode) {
          debugPrint('AndroidOptimizedVideoProcessor: Executing universal user overlay command: $userCommand');
        }

        final userSession = await FFmpegKit.execute(userCommand);
        final userReturnCode = await userSession.getReturnCode();

        if (!ReturnCode.isSuccess(userReturnCode)) {
          final output = await userSession.getOutput();
          if (kDebugMode) {
            debugPrint('AndroidOptimizedVideoProcessor: Universal user overlay failed: $output');
          }
          // Continue with just UI overlay
          finalOutputPath = tempOutputPath;
        } else {
          finalOutputPath = outputPath;
          // Clean up temp file
          await _ensureFileDeleted(tempOutputPath);
        }
      } else {
        // Rename temp file to final output
        await File(tempOutputPath).rename(outputPath);
        finalOutputPath = outputPath;
      }

      onProcessingStep?.call("Universal video processing complete!");
      return finalOutputPath;

    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Universal encoding failed: $e');
      }
      rethrow;
    }
  }

  /// Ensure file is deleted if it exists
  Future<void> _ensureFileDeleted(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        if (kDebugMode) {
          debugPrint('AndroidOptimizedVideoProcessor: Deleted existing file: $filePath');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Failed to delete file $filePath: $e');
      }
    }
  }

  /// Cleanup resources
  void _cleanup() {
    _isProcessing = false;
    _processingTimeout?.cancel();
    _processingTimeout = null;
    _processingCompleter = null;

    // Clear memory buffers
    _memoryBuffers.clear();
  }

  /// Build universal FFmpeg command for UI overlay (works on all Android versions)
  String _buildUniversalFFmpegCommand(String videoPath, String overlayPath, String outputPath,[DeviceCapabilities? deviceCapabilities]) {
      // Use device-aware scaling and positioning if capabilities are available
    if (deviceCapabilities != null) {
      return _buildDeviceAwareFFmpegCommand(videoPath, overlayPath, outputPath, deviceCapabilities);
    }

    // Fallback to original command for backward compatibility
    return '-y -i $videoPath -i $overlayPath '
        '-filter_complex "[1:v]scale=iw*0.55:ih*0.65[ovr];[0:v][ovr]overlay=main_w-overlay_w-9:main_h-overlay_h-10" '
        '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
  }

  /// Build device-aware FFmpeg command with adaptive positioning
  String _buildDeviceAwareFFmpegCommand(
      String videoPath, String overlayPath, String outputPath, DeviceCapabilities capabilities) {

    // Get device-specific scaling factors
    final scaleWidth = capabilities.overlayScaleFactor+0.1;
    final scaleHeight = capabilities.overlayHeightScaleFactor;
    final horizontalMargin = capabilities.overlayHorizontalMargin;
    final verticalMargin = capabilities.overlayVerticalMargin;

    // Calculate safe positioning to ensure nameplate is fully visible
    // Use minimal left margin (maximum 2px) to keep nameplate close to right edge
    const minLeftMargin = 0; // Maximum 2 pixels left margin as requested
    final safeHorizontalMargin = horizontalMargin.clamp(0, 0);
    print("object");
print(minLeftMargin);
print(horizontalMargin);
    if (kDebugMode) {
      debugPrint('AndroidOptimizedVideoProcessor: Using device-aware overlay positioning - '
          'Scale: ${scaleWidth+1}x$scaleHeight, HorizontalMargin: $safeHorizontalMargin, VerticalPosition: bottom-aligned, '
          'Device: ${capabilities.screenWidth}x${capabilities.screenHeight}, MinLeftMargin: $minLeftMargin');
    }

    // Build adaptive FFmpeg command with safe positioning
    // Use max() to ensure overlay doesn't go beyond left edge, position at very bottom
    return '-y -i $videoPath -i $overlayPath '
        '-filter_complex "[1:v]scale=iw*$scaleWidth:ih*$scaleHeight[ovr];[0:v][ovr]overlay=\'max(main_w-overlay_w-$safeHorizontalMargin,$minLeftMargin)\':main_h-overlay_h" '
        '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
  }

/// Build universal user overlay command based on template type (works on all Android versions)
  String _buildUniversalUserOverlayCommand(String inputPath, String overlayPath, String outputPath,  bool? isCenteredImage,[DeviceCapabilities? deviceCapabilities]) {

    // Use device-aware positioning for user overlay as well
    if (deviceCapabilities != null) {
      const userScaleFactor = 0.60; // Reduced from 0.85 to make user image smaller by ~5px

      switch (isCenteredImage) {
        case true :
          // return '-y -i $inputPath -i $overlayPath '
          //     '-filter_complex "[1:v]scale=iw*$userScaleFactor:ih*$userScaleFactor[ovr];[0:v][ovr]overlay=(main_w-overlay_w)/2:main_h-overlay_h" '
          //     '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';

              return '-y -i $inputPath -i $overlayPath '
               '-filter_complex "[1:v]scale=iw*0.7:ih*0.7[ovr];[0:v][ovr]overlay=(main_w-overlay_w)/2:main_h-overlay_h" '
               '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';

        default:
          // Position user image at very bottom-right with minimal right margin (2px)
          const minRightMargin = 2; // Maximum 2 pixels right margin for user image
          return '-y -i $inputPath -i $overlayPath '
              '-filter_complex "[1:v]scale=iw*$userScaleFactor:ih*$userScaleFactor[ovr];[0:v][ovr]overlay=main_w-overlay_w-$minRightMargin:main_h-overlay_h" '
              '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
      }
    }

    switch (isCenteredImage) {
      case true:
        return '-y -i $inputPath -i $overlayPath '
               '-filter_complex "[1:v]scale=iw*0.80:ih*0.80[ovr];[0:v][ovr]overlay=(main_w-overlay_w)/2:main_h-overlay_h" '
               '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
          default:
        return '-y -i $inputPath -i $overlayPath '
               '-filter_complex "[1:v]scale=iw*0.80:ih*0.80[ovr];[0:v][ovr]overlay=main_w-overlay_w-2:main_h-overlay_h" '
               '-c:v libx264 -preset ultrafast -crf 28 -c:a copy $outputPath';
  }
  }
  /// Check for Android 10 MediaCodec issues
  Future<bool> _isAndroid10WithMediaCodecIssues() async {
    try {
      final deviceInfo = await _deviceChannel.invokeMethod<Map>('getDeviceInfo');
      final androidVersion = deviceInfo?['androidVersion'] ?? 0;
      final manufacturer = deviceInfo?['deviceManufacturer']?.toString().toLowerCase() ?? '';

      // Android 10 (API 29) with known problematic manufacturers
      return androidVersion == 29 &&
             (manufacturer.contains('qualcomm') ||
              manufacturer.contains('xiaomi') ||
              manufacturer.contains('samsung') ||
              manufacturer.contains('oppo') ||
              manufacturer.contains('vivo'));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AndroidOptimizedVideoProcessor: Error checking MediaCodec issues: $e');
      }
      return false;
    }
  }

  /// Check if processing is in progress
  bool get isProcessing => _isProcessing;
}

/// Device capabilities data class
class DeviceCapabilities {
  final int totalMemoryMB;
  final int availableMemoryMB;
  final int cpuCores;
  final bool isLowMemoryDevice;
  final int androidVersion;
  final bool hasAndroid11Constraints;
  final int screenWidth;
  final int screenHeight;
  final double density;
  final int densityDpi;
  final double aspectRatio;

  DeviceCapabilities({
    required this.totalMemoryMB,
    required this.availableMemoryMB,
    required this.cpuCores,
    required this.isLowMemoryDevice,
    required this.androidVersion,
    required this.hasAndroid11Constraints,
    required this.screenWidth,
    required this.screenHeight,
    required this.density,
    required this.densityDpi,
    required this.aspectRatio,
  });

  /// Get device tier based on screen size and memory
  DeviceTier get deviceTier {
    if (totalMemoryMB <= 3072 || isLowMemoryDevice) {
      return DeviceTier.lowEnd;
    } else if (totalMemoryMB <= 6144) {
      return DeviceTier.midRange;
    } else {
      return DeviceTier.highEnd;
    }
  }

  /// Check if device has small screen (typically older or budget devices)
  bool get isSmallScreen => screenWidth < 1080 || screenHeight < 1920;

  /// Check if device has large screen (tablets or high-end phones)
  bool get isLargeScreen => screenWidth >= 1440 || screenHeight >= 2560;

  /// Get overlay scale factor based on screen size and density
  double get overlayScaleFactor {
    // Base scale factor - reduced for smaller nameplate width
    double baseFactor = 0.55; // Reduced from 0.58 to make nameplate smaller

    // Adjust based on screen width
    if (screenWidth <= 720) {
      // Small screens (HD and below)
      baseFactor = 0.62; // Reduced from 0.65
    } else if (screenWidth <= 1080) {
      // Standard FHD screens
      baseFactor = 0.55; // Reduced from 0.58
    } else if (screenWidth <= 1440) {
      // QHD screens
      baseFactor = 0.49; // Reduced from 0.52
    } else {
      // 4K and above
      baseFactor = 0.45; // Reduced from 0.48
    }

    // Adjust based on aspect ratio
    if (aspectRatio > 2.0) {
      // Very tall screens (18:9 and above)
      baseFactor *= 0.95;
    } else if (aspectRatio < 1.6) {
      // Wider screens (tablets)
      baseFactor *= 1.1;
    }

    return baseFactor;
  }

  /// Get overlay height scale factor
  double get overlayHeightScaleFactor {
    double baseFactor = 0.65; // Reduced from 0.7 to make nameplate height smaller by ~5px

    // Adjust based on screen height and aspect ratio
    if (aspectRatio > 2.0) {
      // Very tall screens need smaller height factor
      baseFactor = 0.55; // Reduced from 0.6
    } else if (aspectRatio < 1.6) {
      // Wider screens (tablets) can use larger height
      baseFactor = 0.75; // Reduced from 0.8
    }

    return baseFactor;
  }

  /// Get horizontal margin for overlay positioning
  int get overlayHorizontalMargin {
    // Base margin
    int baseMargin = 9;

    // Adjust based on screen width and density
    if (screenWidth <= 720) {
      baseMargin = 6;
    } else if (screenWidth <= 1080) {
      baseMargin = 9;
    } else if (screenWidth <= 1440) {
      baseMargin = 12;
    } else {
      baseMargin = 15;
    }

    // Adjust for density
    return (baseMargin * density).round();
  }

  /// Get vertical margin for overlay positioning
  int get overlayVerticalMargin {
    // Base margin
    int baseMargin = 10;

    // Adjust based on screen height and density
    if (screenHeight <= 1280) {
      baseMargin = 8;
    } else if (screenHeight <= 1920) {
      baseMargin = 10;
    } else if (screenHeight <= 2560) {
      baseMargin = 12;
    } else {
      baseMargin = 15;
    }

    // Adjust for density
    return (baseMargin * density).round();
  }

  @override
  String toString() {
    return 'DeviceCapabilities(totalMemoryMB: $totalMemoryMB, availableMemoryMB: $availableMemoryMB, '
        'cpuCores: $cpuCores, isLowMemoryDevice: $isLowMemoryDevice, androidVersion: $androidVersion, '
        'hasAndroid11Constraints: $hasAndroid11Constraints, screenWidth: $screenWidth, '
        'screenHeight: $screenHeight, density: $density, aspectRatio: $aspectRatio)';
  }
}

/// Device tier enumeration
enum DeviceTier {
  lowEnd,
  midRange,
  highEnd,
}

/// Processing strategy enum
enum ProcessingStrategy {
  isolateOptimized,
  chunkedProcessing,
  lowMemoryMode,
  fallback,
}
