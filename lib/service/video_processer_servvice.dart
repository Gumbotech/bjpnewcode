 
import 'package:bjpnew/locator/app.locator.dart';
import 'package:bjpnew/service/android_optimization.dart';
import 'package:bjpnew/service/session_management_services.dart';
import 'package:bjpnew/service/video_cache_services.dart';
import 'package:bjpnew/service/video_processing_services.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
 
import 'package:screenshot/screenshot.dart';
 
// Re-export types for backward compatibility
 
 

/// Video Processor Service - Coordinator Service following Stacked architecture patterns
/// Orchestrates specialized services while maintaining backward compatibility
/// Uses dependency injection and proper async patterns to prevent ANR issues
class VideoProcessorService {
  // Dependency injection - get services from locator
  VideoCacheService get _cacheService => locator<VideoCacheService>();
  VideoProcessingService get _processingService => locator<VideoProcessingService>();
  SessionManagementService get _sessionService => locator<SessionManagementService>();

  /// Generate a hash from overlay content for cache key generation
  /// This ensures different overlay content creates different cache entries
  Future<String?> _generateOverlayHash(ScreenshotController? controller) async {
    if (controller == null) return null;

    try {
      // Capture the overlay content
      final Uint8List? imageBytes = await controller.capture(pixelRatio: 1.0);
      if (imageBytes == null) return null;

      // Generate hash from the image bytes
      final hash = md5.convert(imageBytes).toString();
      return hash;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error generating overlay hash: $e');
      }
      return null;
    }
  }

  /// Process video with UI overlay - Main coordinator method
  /// Maintains backward compatibility while using specialized services

  Future<String> processVideoWithOverlay({
    required String videoUrl,
    required ScreenshotController uiController,
    ScreenshotController? userPhotoController,
    VoidCallback? onProgress,
    Function(String)? onProcessingStep,
    VideoTemplateType? videoTemplateType,
    bool ? isCenteredImage ,
    DeviceCapabilities? deviceCapabilities,
  }) async {
    try {
      // Generate overlay hashes for cache key generation
      onProcessingStep?.call("Analyzing overlays...");
      final String? uiOverlayHash = await _generateOverlayHash(uiController);
      final String? userOverlayHash = await _generateOverlayHash(userPhotoController);

      // Generate unique identifier for this video with overlay information
      final String uniqueIdentifier = _cacheService.generateUniqueIdentifier(videoUrl);
            
      // Check overlay-aware cache first
      onProcessingStep?.call("Checking cache...");
      final cachedPath = await _cacheService.getCachedVideoPathWithOverlays(
        videoUrl: videoUrl,
        uiOverlayHash: uiOverlayHash,
        userOverlayHash: userOverlayHash,
          additionalContext: videoTemplateType?.toString(),
      );

      if (cachedPath != null) {
        onProcessingStep?.call("Retrieving processed video...");
        return cachedPath;
      }

      // Get session context for processing
      final sessionContext = await _sessionService.getVideoProcessingContext();
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Processing video for user: ${sessionContext?.userId ?? "anonymous"}');
      }

      // Generate processing paths
      final paths = await _processingService.generateProcessingPaths(uniqueIdentifier);

      // Download video
      onProgress?.call();
      onProcessingStep?.call("Downloading video...");
      final videoFile = await _processingService.downloadFile(
        videoUrl,
        'video_$uniqueIdentifier.mp4'
      );

      // Capture and save UI overlay
      onProcessingStep?.call("Preparing video...");
      final uiOverlayPath = await _processingService.captureAndSaveOverlay(
        controller: uiController,
        identifier: uniqueIdentifier,
        overlayType: 'ui',
      );

      // Process video with UI overlay
      onProcessingStep?.call("Processing video...");
      final processedVideoPath = await _processingService.processVideoWithUIOverlay(
        videoPath: videoFile.path,
        overlayPath: uiOverlayPath,
        outputPath: paths.processedVideoPath,
      );

      String finalVideoPath = processedVideoPath;

      // Add user photo overlay if provided
      if (userPhotoController != null) {
        try {
          onProcessingStep?.call("Adding your photo...");
          final userOverlayPath = await _processingService.captureAndSaveOverlay(
            controller: userPhotoController,
            identifier: uniqueIdentifier,
            overlayType: 'user',
          );

          // Process video with user overlay
          finalVideoPath = await _processingService.processVideoWithUserOverlay(
            inputVideoPath: processedVideoPath,
            userOverlayPath: userOverlayPath,
            outputPath: paths.finalVideoPath,
            isCenteredImage: isCenteredImage,
          );

          onProcessingStep?.call("Video ready!");
        } catch (e) {
          if (kDebugMode) {
            debugPrint('VideoProcessorService: Failed to add user photo overlay: $e');
          }
          onProcessingStep?.call("Video ready (without your photo)");
          // Continue with just UI overlay
        }
      } else {
        onProcessingStep?.call("Video ready!");
      }

      // Cache the result with overlay information
      await _cacheService.cacheProcessedVideoWithOverlays(
        videoUrl: videoUrl,
        videoPath: finalVideoPath,
        uiOverlayHash: uiOverlayHash,
        userOverlayHash: userOverlayHash,
        additionalContext: videoTemplateType?.toString(),
      );

      return finalVideoPath;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error processing video: $e');
      }
      onProcessingStep?.call("Error processing video: ${e.toString()}");
      rethrow;
    }
  }

  /// Share a processed video - delegates to processing service
  Future<void> shareProcessedVideo(String videoPath, {String? message}) async {
    try {
      await _processingService.shareVideo(videoPath, message: message);

      if (kDebugMode) {
        debugPrint('VideoProcessorService: Successfully shared video: $videoPath');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error sharing video: $e');
      }
      rethrow;
    }
  }

  /// Clear the video cache - delegates to cache service
  Future<void> clearCache() async {
    try {
      await _cacheService.clearCache();

      if (kDebugMode) {
        debugPrint('VideoProcessorService: Cache cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error clearing cache: $e');
      }
    }
  }

  /// Clear cache for a specific video URL
  /// This is useful when overlays change and we want to force reprocessing
  Future<void> clearCacheForVideo(String videoUrl) async {
    try {
      await _cacheService.clearCacheForVideo(videoUrl);

      if (kDebugMode) {
        debugPrint('VideoProcessorService: Cache cleared for video: $videoUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error clearing cache for video: $e');
      }
    }
  }

  /// Get cache statistics for monitoring
  Future<CacheStatistics> getCacheStatistics() async {
    try {
      return await _cacheService.getCacheStatistics();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error getting cache statistics: $e');
      }
      rethrow;
    }
  }

  /// Perform cache cleanup
  Future<void> performCacheCleanup() async {
    try {
      await _cacheService.performCacheCleanup();

      if (kDebugMode) {
        debugPrint('VideoProcessorService: Cache cleanup completed');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoProcessorService: Error during cache cleanup: $e');
      }
    }
  }
}
