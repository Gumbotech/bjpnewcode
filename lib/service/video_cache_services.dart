// DesignBoxConsulting (bjpnewcode)
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Video Cache Management Service following Stacked architecture patterns
/// Optimized for low-end Android devices to prevent ANR issues and memory problems
/// Implements aggressive cache management with device-specific optimizations
class VideoCacheService {
  // Cache for processed videos to avoid reprocessing
  final Map<String, String> _processedVideoCache = {};

  // Cache metadata for better management
  final Map<String, CacheMetadata> _cacheMetadata = {};

  // Device performance profile
  DevicePerformanceProfile? _deviceProfile;

  // Cache cleanup timer
  DateTime _lastCleanupTime = DateTime.now();

  // Memory pressure monitoring
  bool _isMemoryPressureHigh = false;

  // Progressive cleanup thresholds
  static const int _lowEndMaxCacheSizeMB = 150;
  static const int _midRangeMaxCacheSizeMB = 250;
  static const int _highEndMaxCacheSizeMB = 300;

  // Cache age limits optimized for different device tiers
  static const int _lowEndMaxCacheAgeDays = 3;
  static const int _midRangeMaxCacheAgeDays = 5;
  static const int _highEndMaxCacheAgeDays = 6;

  // Cleanup frequency based on device performance
  static const int _lowEndCleanupIntervalMinutes = 15;
  static const int _midRangeCleanupIntervalMinutes = 30;
  static const int _highEndCleanupIntervalMinutes = 60;

  /// Initialize the service with device performance profiling
  Future<void> initialize() async {
    try {
      _deviceProfile = await _detectDevicePerformance();
      await _initializeMemoryMonitoring();

      if (kDebugMode) {
        debugPrint('VideoCacheService: Initialized with device profile: ${_deviceProfile?.tier}');
        debugPrint('VideoCacheService: Max cache size: ${_getMaxCacheSizeMB()}MB');
        debugPrint('VideoCacheService: Max cache age: ${_getMaxCacheAgeDays()} days');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error during initialization: $e');
      }
      // Fallback to conservative settings
      _deviceProfile = DevicePerformanceProfile(
        tier: DeviceTier.lowEnd,
        totalMemoryMB: 2048,
        availableMemoryMB: 1024,
        cpuCores: 4,
        isLowMemoryDevice: true,
      );
    }
  }

  /// Generate a unique identifier for a video URL
  String generateUniqueIdentifier(String videoUrl) {
    return md5.convert(utf8.encode(videoUrl)).toString();
  }

  /// Generate a unique identifier for a video with overlay information
  /// This ensures different overlays create different cache entries
  String generateUniqueIdentifierWithOverlays({
    required String videoUrl,
    String? uiOverlayHash,
    String? userOverlayHash,
    String? additionalContext,
  }) {
    // Create a composite string that includes all overlay information
    final StringBuffer compositeKey = StringBuffer();
    compositeKey.write(videoUrl);

    if (uiOverlayHash != null) {
      compositeKey.write('_ui:$uiOverlayHash');
    }

    if (userOverlayHash != null) {
      compositeKey.write('_user:$userOverlayHash');
    }

    if (additionalContext != null) {
      compositeKey.write('_ctx:$additionalContext');
    }

    // Generate hash from the composite key
    return md5.convert(utf8.encode(compositeKey.toString())).toString();
  }

  /// Check if a processed video exists in cache with memory pressure awareness
  Future<String?> getCachedVideoPath(String videoUrl) async {
    try {
      // Check memory pressure before cache operations
      await _checkMemoryPressure();

      final String uniqueIdentifier = generateUniqueIdentifier(videoUrl);

      // Check if we have the video in memory cache
      if (_processedVideoCache.containsKey(uniqueIdentifier)) {
        final cachedPath = _processedVideoCache[uniqueIdentifier];
        if (cachedPath != null && await File(cachedPath).exists()) {
          // Update access time for LRU management
          _updateCacheMetadata(uniqueIdentifier, cachedPath);
          if (kDebugMode) {
            debugPrint('VideoCacheService: Using cached video: $cachedPath');
          }
          return cachedPath;
        } else {
          // Remove invalid cache entry
          _processedVideoCache.remove(uniqueIdentifier);
          _cacheMetadata.remove(uniqueIdentifier);
        }
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error checking cache: $e');
      }
      return null;
    }
  }

  /// Check if a processed video with overlays exists in cache
  /// This method considers overlay information for cache lookup
  Future<String?> getCachedVideoPathWithOverlays({
    required String videoUrl,
    String? uiOverlayHash,
    String? userOverlayHash,
    String? additionalContext,
  }) async {
    try {
      // Check memory pressure before cache operations
      await _checkMemoryPressure();

      final String uniqueIdentifier = generateUniqueIdentifierWithOverlays(
        videoUrl: videoUrl,
        uiOverlayHash: uiOverlayHash,
        userOverlayHash: userOverlayHash,
        additionalContext: additionalContext,
      );

      // Check if we have the video in memory cache
      if (_processedVideoCache.containsKey(uniqueIdentifier)) {
        final cachedPath = _processedVideoCache[uniqueIdentifier];
        if (cachedPath != null && await File(cachedPath).exists()) {
          // Update access time for LRU management
          _updateCacheMetadata(uniqueIdentifier, cachedPath);
          if (kDebugMode) {
            debugPrint('VideoCacheService: Using overlay-aware cached video: $cachedPath');
          }
          return cachedPath;
        } else {
          // Remove invalid cache entry
          _processedVideoCache.remove(uniqueIdentifier);
          _cacheMetadata.remove(uniqueIdentifier);
        }
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error checking overlay-aware cache: $e');
      }
      return null;
    }
  }

  /// Cache a processed video with aggressive cleanup for low-end devices
  Future<void> cacheProcessedVideo(String videoUrl, String videoPath) async {
    try {
      final String uniqueIdentifier = generateUniqueIdentifier(videoUrl);

      // Check memory pressure before caching
      await _checkMemoryPressure();

      // Verify the file exists before caching
      if (await File(videoPath).exists()) {
        _processedVideoCache[uniqueIdentifier] = videoPath;
        _updateCacheMetadata(uniqueIdentifier, videoPath);

        if (kDebugMode) {
          debugPrint('VideoCacheService: Cached video: $videoPath');
        }

        // Perform progressive cache cleanup based on device performance
        await _performProgressiveCacheCleanup();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error caching video: $e');
      }
    }
  }

  /// Cache a processed video with overlay information
  /// This ensures videos with different overlays are cached separately
  Future<void> cacheProcessedVideoWithOverlays({
    required String videoUrl,
    required String videoPath,
    String? uiOverlayHash,
    String? userOverlayHash,
    String? additionalContext,
  }) async {
    try {
      final String uniqueIdentifier = generateUniqueIdentifierWithOverlays(
        videoUrl: videoUrl,
        uiOverlayHash: uiOverlayHash,
        userOverlayHash: userOverlayHash,
        additionalContext: additionalContext,
      );

      // Check memory pressure before caching
      await _checkMemoryPressure();

      // Verify the file exists before caching
      if (await File(videoPath).exists()) {
        _processedVideoCache[uniqueIdentifier] = videoPath;
        _updateCacheMetadata(uniqueIdentifier, videoPath);

        if (kDebugMode) {
          debugPrint('VideoCacheService: Cached overlay-aware video: $videoPath with ID: $uniqueIdentifier');
        }

        // Perform progressive cache cleanup based on device performance
        await _performProgressiveCacheCleanup();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error caching overlay-aware video: $e');
      }
    }
  }

  /// Clear all cached videos
  Future<void> clearCache() async {
    try {
      _processedVideoCache.clear();
      _cacheMetadata.clear();

      if (kDebugMode) {
        debugPrint('VideoCacheService: Cache cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error clearing cache: $e');
      }
    }
  }

  /// Clear cached videos for a specific video URL
  /// This is useful when overlays change and we want to force reprocessing
  Future<void> clearCacheForVideo(String videoUrl) async {
    try {
      final List<String> keysToRemove = [];

      // Find all cache entries that contain this video URL
      for (final entry in _processedVideoCache.entries) {
        final cacheKey = entry.key;
        final videoIdentifier = generateUniqueIdentifier(videoUrl);

        // Check if this cache entry is for the specified video
        // (either exact match or overlay-aware cache entry)
        if (cacheKey == videoIdentifier || cacheKey.contains(videoIdentifier)) {
          keysToRemove.add(cacheKey);
        }
      }

      // Remove the found entries
      for (final key in keysToRemove) {
        _processedVideoCache.remove(key);
        _cacheMetadata.remove(key);
      }

      if (kDebugMode) {
        debugPrint('VideoCacheService: Cleared ${keysToRemove.length} cache entries for video: $videoUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error clearing cache for video: $e');
      }
    }
  }

  /// Get cache statistics with device-specific limits
  Future<CacheStatistics> getCacheStatistics() async {
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      int totalFiles = 0;
      int totalSizeMB = 0;

      for (final entry in _processedVideoCache.entries) {
        final file = File(entry.value);
        if (await file.exists()) {
          totalFiles++;
          final fileStat = await file.stat();
          totalSizeMB += (fileStat.size / (1024 * 1024)).round();
        }
      }

      return CacheStatistics(
        totalFiles: totalFiles,
        totalSizeMB: totalSizeMB,
        maxSizeMB: _getMaxCacheSizeMB(),
        cacheHitRate: _calculateCacheHitRate(),
        deviceTier: _deviceProfile?.tier.toString() ?? 'unknown',
        memoryPressure: _isMemoryPressureHigh,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error getting cache statistics: $e');
      }
      return CacheStatistics(
        totalFiles: 0,
        totalSizeMB: 0,
        maxSizeMB: _getMaxCacheSizeMB(),
        cacheHitRate: 0.0,
        deviceTier: 'unknown',
        memoryPressure: false,
      );
    }
  }

  /// Clean up old and large cache files with device-specific thresholds
  Future<void> performCacheCleanup() async {
    try {
      final now = DateTime.now();
      final List<String> toRemove = [];
      final maxAge = _getMaxCacheAgeDays();

      // Find expired cache entries based on device performance
      for (final entry in _cacheMetadata.entries) {
        final metadata = entry.value;
        final age = now.difference(metadata.createdAt).inDays;

        if (age > maxAge) {
          toRemove.add(entry.key);
        }
      }

      // Remove expired entries
      for (final key in toRemove) {
        await _removeCacheEntry(key);
      }

      // Check cache size and remove oldest entries if needed
      await _enforceCacheSizeLimit();

      // Update cleanup time
      _lastCleanupTime = now;

      if (kDebugMode) {
        debugPrint('VideoCacheService: Cache cleanup completed. Removed ${toRemove.length} expired entries');
        debugPrint('VideoCacheService: Device tier: ${_deviceProfile?.tier}, Max age: $maxAge days');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error during cache cleanup: $e');
      }
    }
  }

  /// Update cache metadata for an entry
  void _updateCacheMetadata(String identifier, String path) {
    _cacheMetadata[identifier] = CacheMetadata(
      path: path,
      createdAt: _cacheMetadata[identifier]?.createdAt ?? DateTime.now(),
      lastAccessedAt: DateTime.now(),
    );
  }

  /// Get maximum cache size based on device performance
  int _getMaxCacheSizeMB() {
    if (_deviceProfile == null) return _lowEndMaxCacheSizeMB;

    switch (_deviceProfile!.tier) {
      case DeviceTier.highEnd:
        return _highEndMaxCacheSizeMB;
      case DeviceTier.midRange:
        return _midRangeMaxCacheSizeMB;
      case DeviceTier.lowEnd:
        return _lowEndMaxCacheSizeMB;
    }
  }

  /// Get maximum cache age based on device performance
  int _getMaxCacheAgeDays() {
    if (_deviceProfile == null) return _lowEndMaxCacheAgeDays;

    switch (_deviceProfile!.tier) {
      case DeviceTier.highEnd:
        return _highEndMaxCacheAgeDays;
      case DeviceTier.midRange:
        return _midRangeMaxCacheAgeDays;
      case DeviceTier.lowEnd:
        return _lowEndMaxCacheAgeDays;
    }
  }

  /// Get cleanup interval based on device performance
  int _getCleanupIntervalMinutes() {
    if (_deviceProfile == null) return _lowEndCleanupIntervalMinutes;

    switch (_deviceProfile!.tier) {
      case DeviceTier.highEnd:
        return _highEndCleanupIntervalMinutes;
      case DeviceTier.midRange:
        return _midRangeCleanupIntervalMinutes;
      case DeviceTier.lowEnd:
        return _lowEndCleanupIntervalMinutes;
    }
  }

  /// Remove a specific cache entry
  Future<void> _removeCacheEntry(String identifier) async {
    try {
      final path = _processedVideoCache[identifier];
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
      
      _processedVideoCache.remove(identifier);
      _cacheMetadata.remove(identifier);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error removing cache entry: $e');
      }
    }
  }

  /// Enforce cache size limit by removing oldest entries with device-specific limits
  Future<void> _enforceCacheSizeLimit() async {
    try {
      final stats = await getCacheStatistics();
      final maxCacheSize = _getMaxCacheSizeMB();

      if (stats.totalSizeMB > maxCacheSize) {
        // Sort entries by last accessed time (oldest first)
        final sortedEntries = _cacheMetadata.entries.toList()
          ..sort((a, b) => a.value.lastAccessedAt.compareTo(b.value.lastAccessedAt));

        // Remove oldest entries until under size limit
        for (final entry in sortedEntries) {
          await _removeCacheEntry(entry.key);

          final newStats = await getCacheStatistics();
          if (newStats.totalSizeMB <= maxCacheSize * 0.8) { // Leave 20% buffer
            break;
          }
        }

        if (kDebugMode) {
          debugPrint('VideoCacheService: Enforced cache size limit: ${maxCacheSize}MB');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error enforcing cache size limit: $e');
      }
    }
  }

  /// Calculate cache hit rate for performance monitoring
  double _calculateCacheHitRate() {
    // This would need to be implemented with actual hit/miss tracking
    // For now, return a placeholder value
    return 0.0;
  }

  /// Detect device performance characteristics
  Future<DevicePerformanceProfile> _detectDevicePerformance() async {
    try {
      // Get device memory information
      final totalMemoryMB = await _getTotalMemoryMB();
      final availableMemoryMB = await _getAvailableMemoryMB();
      final cpuCores = Platform.numberOfProcessors;

      // Determine device tier based on memory and CPU
      DeviceTier tier;
      bool isLowMemoryDevice = false;

      if (totalMemoryMB <= 3072) { // 3GB or less
        tier = DeviceTier.lowEnd;
        isLowMemoryDevice = true;
      } else if (totalMemoryMB <= 6144) { // 6GB or less
        tier = DeviceTier.midRange;
        isLowMemoryDevice = totalMemoryMB <= 4096; // 4GB or less
      } else {
        tier = DeviceTier.highEnd;
        isLowMemoryDevice = false;
      }

      // Adjust tier based on CPU cores
      if (cpuCores <= 4 && tier == DeviceTier.highEnd) {
        tier = DeviceTier.midRange;
      } else if (cpuCores <= 2) {
        tier = DeviceTier.lowEnd;
        isLowMemoryDevice = true;
      }

      return DevicePerformanceProfile(
        tier: tier,
        totalMemoryMB: totalMemoryMB,
        availableMemoryMB: availableMemoryMB,
        cpuCores: cpuCores,
        isLowMemoryDevice: isLowMemoryDevice,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error detecting device performance: $e');
      }
      // Fallback to conservative low-end profile
      return DevicePerformanceProfile(
        tier: DeviceTier.lowEnd,
        totalMemoryMB: 2048,
        availableMemoryMB: 1024,
        cpuCores: 4,
        isLowMemoryDevice: true,
      );
    }
  }

  /// Get total device memory in MB
  Future<int> _getTotalMemoryMB() async {
    try {
      if (Platform.isAndroid) {
        // Use platform channel to get Android memory info
        const platform = MethodChannel('device_info');
        final result = await platform.invokeMethod('getTotalMemory');
        return (result / (1024 * 1024)).round();
      }
      // Fallback for other platforms
      return 4096; // 4GB default
    } catch (e) {
      return 2048; // 2GB conservative fallback
    }
  }

  /// Get available device memory in MB
  Future<int> _getAvailableMemoryMB() async {
    try {
      if (Platform.isAndroid) {
        const platform = MethodChannel('device_info');
        final result = await platform.invokeMethod('getAvailableMemory');
        return (result / (1024 * 1024)).round();
      }
      // Fallback for other platforms
      return 2048; // 2GB default
    } catch (e) {
      return 1024; // 1GB conservative fallback
    }
  }

  /// Initialize memory monitoring
  Future<void> _initializeMemoryMonitoring() async {
    try {
      // Set up periodic memory pressure checks for low-end devices
      if (_deviceProfile?.isLowMemoryDevice == true) {
        // Check memory pressure every 30 seconds on low-end devices
        Timer.periodic(const Duration(seconds: 30), (timer) {
          _checkMemoryPressure();
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error initializing memory monitoring: $e');
      }
    }
  }

  /// Check memory pressure and trigger cleanup if needed
  Future<void> _checkMemoryPressure() async {
    try {
      final availableMemory = await _getAvailableMemoryMB();
      final totalMemory = _deviceProfile?.totalMemoryMB ?? 4096;
      final memoryUsagePercent = ((totalMemory - availableMemory) / totalMemory) * 100;

      // Consider memory pressure high if usage > 85% on low-end devices, 90% on others
      final threshold = _deviceProfile?.isLowMemoryDevice == true ? 85.0 : 90.0;
      _isMemoryPressureHigh = memoryUsagePercent > threshold;

      if (_isMemoryPressureHigh) {
        if (kDebugMode) {
          debugPrint('VideoCacheService: High memory pressure detected (${memoryUsagePercent.toStringAsFixed(1)}%)');
        }
        // Trigger aggressive cleanup
        await _performEmergencyCleanup();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error checking memory pressure: $e');
      }
    }
  }

  /// Perform progressive cache cleanup based on device performance
  Future<void> _performProgressiveCacheCleanup() async {
    try {
      final now = DateTime.now();
      final cleanupInterval = Duration(minutes: _getCleanupIntervalMinutes());

      // Check if it's time for cleanup
      if (now.difference(_lastCleanupTime) >= cleanupInterval) {
        await performCacheCleanup();
      }

      // For low-end devices, also check memory pressure
      if (_deviceProfile?.isLowMemoryDevice == true) {
        await _checkMemoryPressure();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error during progressive cleanup: $e');
      }
    }
  }

  /// Perform emergency cleanup when memory pressure is high
  Future<void> _performEmergencyCleanup() async {
    try {
      // Remove 50% of cache entries, starting with oldest
      final sortedEntries = _cacheMetadata.entries.toList()
        ..sort((a, b) => a.value.lastAccessedAt.compareTo(b.value.lastAccessedAt));

      final entriesToRemove = (sortedEntries.length * 0.5).round();

      for (int i = 0; i < entriesToRemove && i < sortedEntries.length; i++) {
        await _removeCacheEntry(sortedEntries[i].key);
      }

      if (kDebugMode) {
        debugPrint('VideoCacheService: Emergency cleanup removed $entriesToRemove entries');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoCacheService: Error during emergency cleanup: $e');
      }
    }
  }
}

/// Cache metadata for better cache management
class CacheMetadata {
  final String path;
  final DateTime createdAt;
  final DateTime lastAccessedAt;

  CacheMetadata({
    required this.path,
    required this.createdAt,
    required this.lastAccessedAt,
  });
}

/// Cache statistics for monitoring and debugging with device-specific information
class CacheStatistics {
  final int totalFiles;
  final int totalSizeMB;
  final int maxSizeMB;
  final double cacheHitRate;
  final String deviceTier;
  final bool memoryPressure;

  CacheStatistics({
    required this.totalFiles,
    required this.totalSizeMB,
    required this.maxSizeMB,
    required this.cacheHitRate,
    required this.deviceTier,
    required this.memoryPressure,
  });

  @override
  String toString() {
    return 'CacheStatistics(files: $totalFiles, size: ${totalSizeMB}MB/${maxSizeMB}MB, hitRate: ${(cacheHitRate * 100).toStringAsFixed(1)}%, tier: $deviceTier, memoryPressure: $memoryPressure)';
  }
}

/// Device performance tiers for cache optimization
enum DeviceTier {
  lowEnd,
  midRange,
  highEnd,
}

/// Device performance profile for cache optimization
class DevicePerformanceProfile {
  final DeviceTier tier;
  final int totalMemoryMB;
  final int availableMemoryMB;
  final int cpuCores;
  final bool isLowMemoryDevice;

  DevicePerformanceProfile({
    required this.tier,
    required this.totalMemoryMB,
    required this.availableMemoryMB,
    required this.cpuCores,
    required this.isLowMemoryDevice,
  });

  @override
  String toString() {
    return 'DevicePerformanceProfile(tier: $tier, totalMemory: ${totalMemoryMB}MB, availableMemory: ${availableMemoryMB}MB, cpuCores: $cpuCores, isLowMemory: $isLowMemoryDevice)';
  }
}
