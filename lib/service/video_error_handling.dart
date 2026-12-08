// DesignBoxConsulting (bjpnewcode)
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:stacked/stacked.dart';

/// Video Error Handling Service using Stacked state management
/// Provides comprehensive error handling for video processing operations
class VideoErrorHandlingService extends BaseViewModel {
  
  // Error tracking
  final Map<String, VideoProcessingError> _activeErrors = {};
  final List<VideoProcessingError> _errorHistory = [];
  final int _maxErrorHistorySize = 50;
  
  // Error statistics
  int _totalErrors = 0;
  int _memoryErrors = 0;
  int _processingErrors = 0;
  int _networkErrors = 0;
  int _unknownErrors = 0;
  
  // Stream controller for error events
  final StreamController<VideoErrorEvent> _errorEventController = StreamController.broadcast();
  
  /// Stream of error events for UI to listen to
  Stream<VideoErrorEvent> get errorEventStream => _errorEventController.stream;
  
  /// Get current active errors
  Map<String, VideoProcessingError> get activeErrors => Map.unmodifiable(_activeErrors);
  
  /// Get error history
  List<VideoProcessingError> get errorHistory => List.unmodifiable(_errorHistory);
  
  /// Get error statistics
  VideoErrorStatistics get errorStatistics => VideoErrorStatistics(
    totalErrors: _totalErrors,
    memoryErrors: _memoryErrors,
    processingErrors: _processingErrors,
    networkErrors: _networkErrors,
    unknownErrors: _unknownErrors,
  );

  /// Handle video processing error
  Future<void> handleVideoError({
    required String videoId,
    required VideoErrorType errorType,
    required String errorMessage,
    String? technicalDetails,
    Map<String, dynamic>? errorContext,
    bool shouldRetry = false,
  }) async {
    try {
      // Create error object
      final error = VideoProcessingError(
        id: _generateErrorId(),
        videoId: videoId,
        errorType: errorType,
        errorMessage: errorMessage,
        technicalDetails: technicalDetails,
        errorContext: errorContext ?? {},
        timestamp: DateTime.now(),
        shouldRetry: shouldRetry,
        retryCount: 0,
      );

      // Add to active errors
      _activeErrors[videoId] = error;
      
      // Add to history
      _addToErrorHistory(error);
      
      // Update statistics
      _updateErrorStatistics(errorType);
      
      // Emit error event
      _errorEventController.add(VideoErrorEvent(
        type: VideoErrorEventType.errorOccurred,
        error: error,
      ));
      
      // Log error for debugging
      if (kDebugMode) {
        debugPrint('VideoErrorHandlingService: Error for video $videoId');
        debugPrint('Type: $errorType');
        debugPrint('Message: $errorMessage');
        if (technicalDetails != null) {
          debugPrint('Technical Details: $technicalDetails');
        }
      }
      
      // Notify listeners
      notifyListeners();
      
      // Handle automatic retry if applicable
      if (shouldRetry && _shouldAutoRetry(error)) {
        _scheduleAutoRetry(error);
      }
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('VideoErrorHandlingService: Error handling video error: $e');
      }
    }
  }

  /// Handle memory validation error specifically
  Future<void> handleMemoryError({
    required String videoId,
    required int availableMemoryMB,
    required int requiredMemoryMB,
    required String recommendedAction,
  }) async {
    final errorMessage = 'Insufficient memory for video processing.\n\n'
                        'Available: ${availableMemoryMB}MB\n'
                        'Required: ${requiredMemoryMB}MB\n\n'
                        '$recommendedAction';
    
    await handleVideoError(
      videoId: videoId,
      errorType: VideoErrorType.insufficientMemory,
      errorMessage: errorMessage,
      technicalDetails: 'Memory deficit: ${requiredMemoryMB - availableMemoryMB}MB',
      errorContext: {
        'availableMemoryMB': availableMemoryMB,
        'requiredMemoryMB': requiredMemoryMB,
        'memoryDeficitMB': requiredMemoryMB - availableMemoryMB,
        'recommendedAction': recommendedAction,
      },
      shouldRetry: false, // Memory errors typically don't auto-retry
    );
  }

  /// Handle video processing failure
  Future<void> handleProcessingError({
    required String videoId,
    required String errorMessage,
    String? ffmpegOutput,
    int? exitCode,
    bool shouldRetry = true,
  }) async {
    // Analyze error to determine specific type
    final errorType = _analyzeProcessingError(errorMessage, ffmpegOutput, exitCode);
    
    final technicalDetails = _buildTechnicalDetails(ffmpegOutput, exitCode);
    
    await handleVideoError(
      videoId: videoId,
      errorType: errorType,
      errorMessage: _getUserFriendlyErrorMessage(errorType, errorMessage),
      technicalDetails: technicalDetails,
      errorContext: {
        'originalErrorMessage': errorMessage,
        'ffmpegOutput': ffmpegOutput,
        'exitCode': exitCode,
      },
      shouldRetry: shouldRetry,
    );
  }

  /// Handle network-related errors
  Future<void> handleNetworkError({
    required String videoId,
    required String errorMessage,
    int? statusCode,
    String? url,
    bool shouldRetry = true,
  }) async {
    await handleVideoError(
      videoId: videoId,
      errorType: VideoErrorType.networkError,
      errorMessage: 'Network error occurred while processing video.\n\n'
                   'Please check your internet connection and try again.',
      technicalDetails: errorMessage,
      errorContext: {
        'statusCode': statusCode,
        'url': url,
        'originalErrorMessage': errorMessage,
      },
      shouldRetry: shouldRetry,
    );
  }

  /// Clear error for specific video
  void clearVideoError(String videoId) {
    final error = _activeErrors.remove(videoId);
    if (error != null) {
      _errorEventController.add(VideoErrorEvent(
        type: VideoErrorEventType.errorCleared,
        error: error,
      ));
      notifyListeners();
    }
  }

  /// Clear all errors
  void clearAllErrors() {
    final clearedErrors = List<VideoProcessingError>.from(_activeErrors.values);
    _activeErrors.clear();
    
    for (final error in clearedErrors) {
      _errorEventController.add(VideoErrorEvent(
        type: VideoErrorEventType.errorCleared,
        error: error,
      ));
    }
    
    notifyListeners();
  }

  /// Retry video processing
  Future<void> retryVideoProcessing(String videoId) async {
    final error = _activeErrors[videoId];
    if (error != null) {
      error.retryCount++;
      
      _errorEventController.add(VideoErrorEvent(
        type: VideoErrorEventType.retryAttempted,
        error: error,
      ));
      
      // Clear the error temporarily
      _activeErrors.remove(videoId);
      notifyListeners();
      
      if (kDebugMode) {
        debugPrint('VideoErrorHandlingService: Retrying video processing for $videoId (attempt ${error.retryCount})');
      }
    }
  }

  /// Generate unique error ID
  String _generateErrorId() {
    return 'error_${DateTime.now().millisecondsSinceEpoch}_${_totalErrors}';
  }

  /// Add error to history
  void _addToErrorHistory(VideoProcessingError error) {
    _errorHistory.add(error);
    
    // Maintain history size limit
    if (_errorHistory.length > _maxErrorHistorySize) {
      _errorHistory.removeAt(0);
    }
  }

  /// Update error statistics
  void _updateErrorStatistics(VideoErrorType errorType) {
    _totalErrors++;
    
    switch (errorType) {
      case VideoErrorType.insufficientMemory:
        _memoryErrors++;
        break;
      case VideoErrorType.processingFailed:
      case VideoErrorType.ffmpegError:
      case VideoErrorType.fileNotFound:
      case VideoErrorType.invalidFormat:
        _processingErrors++;
        break;
      case VideoErrorType.networkError:
      case VideoErrorType.downloadFailed:
        _networkErrors++;
        break;
      case VideoErrorType.unknown:
        _unknownErrors++;
        break;
    }
  }

  /// Analyze processing error to determine specific type
  VideoErrorType _analyzeProcessingError(String errorMessage, String? ffmpegOutput, int? exitCode) {
    final lowerErrorMessage = errorMessage.toLowerCase();
    final lowerFfmpegOutput = ffmpegOutput?.toLowerCase() ?? '';
    
    if (lowerErrorMessage.contains('memory') || lowerErrorMessage.contains('out of memory')) {
      return VideoErrorType.insufficientMemory;
    } else if (lowerErrorMessage.contains('file not found') || lowerErrorMessage.contains('no such file')) {
      return VideoErrorType.fileNotFound;
    } else if (lowerErrorMessage.contains('invalid') || lowerErrorMessage.contains('unsupported format')) {
      return VideoErrorType.invalidFormat;
    } else if (lowerFfmpegOutput.contains('ffmpeg') || exitCode != null) {
      return VideoErrorType.ffmpegError;
    } else {
      return VideoErrorType.processingFailed;
    }
  }

  /// Build technical details string
  String _buildTechnicalDetails(String? ffmpegOutput, int? exitCode) {
    final details = <String>[];
    
    if (exitCode != null) {
      details.add('Exit Code: $exitCode');
    }
    
    if (ffmpegOutput != null && ffmpegOutput.isNotEmpty) {
      details.add('FFmpeg Output: $ffmpegOutput');
    }
    
    return details.join('\n');
  }

  /// Get user-friendly error message
  String _getUserFriendlyErrorMessage(VideoErrorType errorType, String originalMessage) {
    switch (errorType) {
      case VideoErrorType.insufficientMemory:
        return 'Not enough memory to process this video. Please close other apps and try again.';
      case VideoErrorType.fileNotFound:
        return 'Video file not found. Please check if the file exists and try again.';
      case VideoErrorType.invalidFormat:
        return 'Unsupported video format. Please try with a different video file.';
      case VideoErrorType.ffmpegError:
        return 'Video processing failed due to encoding issues. Please try again or use a different video.';
      case VideoErrorType.networkError:
        return 'Network connection error. Please check your internet connection and try again.';
      case VideoErrorType.downloadFailed:
        return 'Failed to download video. Please check your internet connection and try again.';
      case VideoErrorType.processingFailed:
        return 'Video processing failed. Please try again or contact support if the issue persists.';
      case VideoErrorType.unknown:
        return 'An unexpected error occurred. Please try again or contact support if the issue persists.';
    }
  }

  /// Check if error should be automatically retried
  bool _shouldAutoRetry(VideoProcessingError error) {
    // Don't auto-retry memory errors
    if (error.errorType == VideoErrorType.insufficientMemory) {
      return false;
    }
    
    // Don't auto-retry if already retried too many times
    if (error.retryCount >= 3) {
      return false;
    }
    
    // Auto-retry network errors and some processing errors
    return error.errorType == VideoErrorType.networkError ||
           error.errorType == VideoErrorType.downloadFailed ||
           error.errorType == VideoErrorType.processingFailed;
  }

  /// Schedule automatic retry
  void _scheduleAutoRetry(VideoProcessingError error) {
    final retryDelay = Duration(seconds: (error.retryCount + 1) * 5); // Exponential backoff
    
    Timer(retryDelay, () {
      if (_activeErrors.containsKey(error.videoId)) {
        retryVideoProcessing(error.videoId);
      }
    });
  }

  /// Dispose resources
  @override
  void dispose() {
    _errorEventController.close();
    super.dispose();
  }
}

/// Video error types
enum VideoErrorType {
  insufficientMemory,
  processingFailed,
  ffmpegError,
  fileNotFound,
  invalidFormat,
  networkError,
  downloadFailed,
  unknown,
}

/// Video processing error
class VideoProcessingError {
  final String id;
  final String videoId;
  final VideoErrorType errorType;
  final String errorMessage;
  final String? technicalDetails;
  final Map<String, dynamic> errorContext;
  final DateTime timestamp;
  final bool shouldRetry;
  int retryCount;

  VideoProcessingError({
    required this.id,
    required this.videoId,
    required this.errorType,
    required this.errorMessage,
    this.technicalDetails,
    required this.errorContext,
    required this.timestamp,
    required this.shouldRetry,
    required this.retryCount,
  });
}

/// Video error event types
enum VideoErrorEventType {
  errorOccurred,
  errorCleared,
  retryAttempted,
}

/// Video error event
class VideoErrorEvent {
  final VideoErrorEventType type;
  final VideoProcessingError error;

  VideoErrorEvent({
    required this.type,
    required this.error,
  });
}

/// Video error statistics
class VideoErrorStatistics {
  final int totalErrors;
  final int memoryErrors;
  final int processingErrors;
  final int networkErrors;
  final int unknownErrors;

  VideoErrorStatistics({
    required this.totalErrors,
    required this.memoryErrors,
    required this.processingErrors,
    required this.networkErrors,
    required this.unknownErrors,
  });

  double get memoryErrorRate => totalErrors > 0 ? (memoryErrors / totalErrors) * 100 : 0.0;
  double get processingErrorRate => totalErrors > 0 ? (processingErrors / totalErrors) * 100 : 0.0;
  double get networkErrorRate => totalErrors > 0 ? (networkErrors / totalErrors) * 100 : 0.0;
}
