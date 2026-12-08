// DesignBoxConsulting (bjpnewcode)
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Memory Validation Service for video processing
/// Checks if device has sufficient memory before starting video operations
class MemoryValidationService {
  
  // Memory requirements for different video operations (in MB) - Optimized for low-end devices
  static const int _minMemoryForVideoProcessing = 256; // 256MB minimum (reduced from 512MB)
  static const int _minMemoryForHDProcessing = 512;    // 512MB for HD videos (reduced from 1GB)
  static const int _minMemoryFor4KProcessing = 1024;   // 1GB for 4K videos (reduced from 2GB)
  
  // Memory buffer to keep system stable (in MB) - Reduced for low-end devices
  static const int _systemMemoryBuffer = 128; // 128MB buffer for system (reduced from 256MB)
  
  /// Check if device has sufficient memory for video processing
  Future<MemoryValidationResult> validateMemoryForVideoProcessing({
    required VideoProcessingType processingType,
    int? customMemoryRequirement,
  }) async {
    try {
      // Get current memory status
      final memoryStatus = await _getCurrentMemoryStatus();
      
      // Determine required memory based on processing type
      final requiredMemory = customMemoryRequirement ?? _getRequiredMemory(processingType);
      
      // Calculate available memory after system buffer
      final availableMemoryForProcessing = memoryStatus.availableMemoryMB - _systemMemoryBuffer;
      
      // Check if we have sufficient memory
      final hasSufficientMemory = availableMemoryForProcessing >= requiredMemory;
      
      if (kDebugMode) {
        debugPrint('MemoryValidationService: Available memory: ${memoryStatus.availableMemoryMB}MB');
        debugPrint('MemoryValidationService: Required memory: ${requiredMemory}MB');
        debugPrint('MemoryValidationService: Has sufficient memory: $hasSufficientMemory');
      }
      
      return MemoryValidationResult(
        hasSufficientMemory: hasSufficientMemory,
        availableMemoryMB: memoryStatus.availableMemoryMB,
        requiredMemoryMB: requiredMemory,
        totalMemoryMB: memoryStatus.totalMemoryMB,
        memoryUsagePercent: memoryStatus.memoryUsagePercent,
        recommendedAction: _getRecommendedAction(
          hasSufficientMemory, 
          availableMemoryForProcessing, 
          requiredMemory
        ),
        errorMessage: hasSufficientMemory ? null : _generateInsufficientMemoryMessage(
          availableMemoryForProcessing, 
          requiredMemory
        ),
      );
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MemoryValidationService: Error validating memory: $e');
      }
      
      // Return conservative result on error
      return MemoryValidationResult(
        hasSufficientMemory: false,
        availableMemoryMB: 0,
        requiredMemoryMB: _minMemoryForVideoProcessing,
        totalMemoryMB: 0,
        memoryUsagePercent: 100.0,
        recommendedAction: MemoryRecommendedAction.closeAppsAndRetry,
        errorMessage: 'Unable to check device memory. Please ensure you have sufficient memory and try again.',
      );
    }
  }

  /// Get current memory status from device
  Future<DeviceMemoryStatus> _getCurrentMemoryStatus() async {
    try {
      // Use platform channel to get accurate memory information
      const platform = MethodChannel('device_memory_info');
      
      final totalMemory = await platform.invokeMethod<int>('getTotalMemory') ?? 0;
      final availableMemory = await platform.invokeMethod<int>('getAvailableMemory') ?? 0;
      
      final totalMemoryMB = (totalMemory / (1024 * 1024)).round();
      final availableMemoryMB = (availableMemory / (1024 * 1024)).round();
      final usedMemoryMB = totalMemoryMB - availableMemoryMB;
      final memoryUsagePercent = totalMemoryMB > 0 ? (usedMemoryMB / totalMemoryMB) * 100 : 100.0;
      
      return DeviceMemoryStatus(
        totalMemoryMB: totalMemoryMB,
        availableMemoryMB: availableMemoryMB,
        usedMemoryMB: usedMemoryMB,
        memoryUsagePercent: memoryUsagePercent,
      );
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MemoryValidationService: Platform channel error, using fallback: $e');
      }
      
      // Fallback to conservative estimates
      return _getFallbackMemoryStatus();
    }
  }

  /// Get fallback memory status when platform channel fails
  DeviceMemoryStatus _getFallbackMemoryStatus() {
    // Conservative estimates for different platforms
    int estimatedTotalMemory;
    int estimatedAvailableMemory;
    
    if (Platform.isAndroid) {
      // Conservative Android estimates
      estimatedTotalMemory = 3072; // 3GB
      estimatedAvailableMemory = 1024; // 1GB available
    } else if (Platform.isIOS) {
      // Conservative iOS estimates
      estimatedTotalMemory = 4096; // 4GB
      estimatedAvailableMemory = 1536; // 1.5GB available
    } else {
      // Very conservative for other platforms
      estimatedTotalMemory = 2048; // 2GB
      estimatedAvailableMemory = 512; // 512MB available
    }
    
    final usedMemory = estimatedTotalMemory - estimatedAvailableMemory;
    final memoryUsagePercent = (usedMemory / estimatedTotalMemory) * 100;
    
    return DeviceMemoryStatus(
      totalMemoryMB: estimatedTotalMemory,
      availableMemoryMB: estimatedAvailableMemory,
      usedMemoryMB: usedMemory,
      memoryUsagePercent: memoryUsagePercent,
    );
  }

  /// Get required memory based on processing type
  int _getRequiredMemory(VideoProcessingType processingType) {
    switch (processingType) {
      case VideoProcessingType.basic:
        return _minMemoryForVideoProcessing;
      case VideoProcessingType.hd:
        return _minMemoryForHDProcessing;
      case VideoProcessingType.fourK:
        return _minMemoryFor4KProcessing;
      case VideoProcessingType.overlay:
        return _minMemoryForVideoProcessing + 128; // Extra 128MB for overlay processing
      case VideoProcessingType.compression:
        return _minMemoryForVideoProcessing + 256; // Extra 256MB for compression
    }
  }

  /// Get recommended action based on memory status
  MemoryRecommendedAction _getRecommendedAction(
    bool hasSufficientMemory, 
    int availableMemory, 
    int requiredMemory
  ) {
    if (hasSufficientMemory) {
      return MemoryRecommendedAction.proceed;
    }
    
    final memoryDeficit = requiredMemory - availableMemory;
    
    if (memoryDeficit <= 128) {
      return MemoryRecommendedAction.closeAppsAndRetry;
    } else if (memoryDeficit <= 512) {
      return MemoryRecommendedAction.restartAppAndRetry;
    } else {
      return MemoryRecommendedAction.deviceNotSupported;
    }
  }

  /// Generate user-friendly insufficient memory message
  String _generateInsufficientMemoryMessage(int availableMemory, int requiredMemory) {
    final memoryDeficit = requiredMemory - availableMemory;
    
    return 'Insufficient memory for video processing.\n\n'
           'Required: ${requiredMemory}MB\n'
           'Available: ${availableMemory}MB\n'
           'Need: ${memoryDeficit}MB more\n\n'
           'Please close other apps and try again.';
  }

  /// Check if device is low memory device
  Future<bool> isLowMemoryDevice() async {
    try {
      final memoryStatus = await _getCurrentMemoryStatus();
      return memoryStatus.totalMemoryMB <= 3072; // 3GB or less is considered low memory
    } catch (e) {
      return true; // Conservative assumption on error
    }
  }

  /// Get memory optimization suggestions
  List<String> getMemoryOptimizationSuggestions(MemoryValidationResult result) {
    final suggestions = <String>[];
    
    switch (result.recommendedAction) {
      case MemoryRecommendedAction.closeAppsAndRetry:
        suggestions.addAll([
          'Close unused apps running in the background',
          'Clear recent apps from the app switcher',
          'Wait a few moments and try again',
        ]);
        break;
        
      case MemoryRecommendedAction.restartAppAndRetry:
        suggestions.addAll([
          'Restart this app to free up memory',
          'Close all other apps',
          'Clear device cache if possible',
          'Try processing a smaller video file',
        ]);
        break;
        
      case MemoryRecommendedAction.deviceNotSupported:
        suggestions.addAll([
          'Your device may not have enough memory for this operation',
          'Try processing smaller video files',
          'Consider using a device with more memory',
          'Contact support if this issue persists',
        ]);
        break;
        
      case MemoryRecommendedAction.proceed:
        // No suggestions needed
        break;
    }
    
    return suggestions;
  }
}

/// Video processing types with different memory requirements
enum VideoProcessingType {
  basic,
  hd,
  fourK,
  overlay,
  compression,
}

/// Memory validation result
class MemoryValidationResult {
  final bool hasSufficientMemory;
  final int availableMemoryMB;
  final int requiredMemoryMB;
  final int totalMemoryMB;
  final double memoryUsagePercent;
  final MemoryRecommendedAction recommendedAction;
  final String? errorMessage;

  MemoryValidationResult({
    required this.hasSufficientMemory,
    required this.availableMemoryMB,
    required this.requiredMemoryMB,
    required this.totalMemoryMB,
    required this.memoryUsagePercent,
    required this.recommendedAction,
    this.errorMessage,
  });
}

/// Device memory status
class DeviceMemoryStatus {
  final int totalMemoryMB;
  final int availableMemoryMB;
  final int usedMemoryMB;
  final double memoryUsagePercent;

  DeviceMemoryStatus({
    required this.totalMemoryMB,
    required this.availableMemoryMB,
    required this.usedMemoryMB,
    required this.memoryUsagePercent,
  });
}

/// Recommended actions based on memory status
enum MemoryRecommendedAction {
  proceed,
  closeAppsAndRetry,
  restartAppAndRetry,
  deviceNotSupported,
}
