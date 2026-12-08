// DesignBoxConsulting (bjpnewcode)
 import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// A singleton class to manage video controllers across the app
/// This ensures only one video plays at a time and limits active controllers
class VideoControllerManager extends ChangeNotifier {
  // Singleton instance
  static final VideoControllerManager _instance = VideoControllerManager._internal();

  factory VideoControllerManager() {
    return _instance;
  }

  VideoControllerManager._internal();

  // Map to store all active video controllers with their unique keys
  final Map<String, VideoPlayerController> _controllers = {};

  // List to track registration order for LRU disposal
  final List<String> _registrationOrder = [];

  // Maximum number of active controllers to prevent memory issues
  static const int _maxActive = 5;
   // Currently active video key
  String? _activeVideoKey;

  // Set to track disposed controller keys
  final Set<String> _disposedControllers = {};

  /// Register a video controller with a unique key
  /// Automatically disposes oldest controllers if limit exceeded
  void registerController(String key, VideoPlayerController controller) {
    // If controller already exists, don't re-register
    if (_controllers.containsKey(key)) {
      debugPrint('Controller already registered: $key');
      return;
    }

    // Remove from disposed set if it was previously disposed
    _disposedControllers.remove(key);

    // Add to controllers map and registration order
    _controllers[key] = controller;
    _registrationOrder.add(key);

    debugPrint('Registered video controller: $key (Total: ${_controllers.length})');

    // Auto-dispose oldest controllers if we exceed the limit
    while (_controllers.length > _maxActive) {
      final oldestKey = _registrationOrder.removeAt(0);
      final oldestController = _controllers.remove(oldestKey);

      if (oldestController != null) {
        debugPrint('Auto-disposing oldest controller: $oldestKey');

        // Mark as disposed before actually disposing
        _disposedControllers.add(oldestKey);

        try {
          oldestController.dispose();
        } catch (e) {
          debugPrint('Error disposing controller $oldestKey: $e');
        }

        // Clear active video if it was the disposed one
        if (_activeVideoKey == oldestKey) {
          _activeVideoKey = null;
        }
      }
    }

    notifyListeners();
  }
  
  /// Check if a controller is disposed
  bool isControllerDisposed(String key) {
    return _disposedControllers.contains(key);
  }

  /// Unregister a video controller when it's disposed
  void unregisterController(String key) {
    _controllers.remove(key);
    _registrationOrder.remove(key);

    // Mark as disposed
    _disposedControllers.add(key);

    if (_activeVideoKey == key) {
      _activeVideoKey = null;
    }

    debugPrint('Unregistered video controller: $key (Remaining: ${_controllers.length})');
    notifyListeners();
  }
  
  /// Set a video as active and pause all others
  void setActiveVideo(String key) {
    if (_activeVideoKey == key) return;

    // Pause all other videos - check if controller is not disposed
    final controllersToRemove = <String>[];

    _controllers.forEach((videoKey, controller) {
      if (videoKey != key) {
        try {
          if (controller.value.isPlaying) {
            controller.pause();
            debugPrint('Paused video: $videoKey');
          }
        } catch (e) {
          debugPrint('Error pausing video $videoKey: $e');
          controllersToRemove.add(videoKey);
        }
      }
    });

    // Remove disposed controllers
    for (final videoKey in controllersToRemove) {
      _controllers.remove(videoKey);
      _registrationOrder.remove(videoKey);
    }

    // Play the active video if it exists and is initialized
    final activeController = _controllers[key];
    if (activeController != null) {
      try {
        if (activeController.value.isInitialized && !activeController.value.isPlaying) {
          activeController.play();
          debugPrint('Playing video: $key');
        }
      } catch (e) {
        debugPrint('Error playing video $key: $e');
        // Remove disposed controller
        _controllers.remove(key);
        _registrationOrder.remove(key);
        notifyListeners();
        return;
      }
    }

    _activeVideoKey = key;
    notifyListeners();
  }
  
  /// Pause all videos
  void pauseAllVideos() {
    final controllersToRemove = <String>[];

    _controllers.forEach((key, controller) {
      try {
        if (controller.value.isPlaying) {
          controller.pause();
          debugPrint('Paused video: $key');
        }
      } catch (e) {
        debugPrint('Error pausing video $key: $e');
        controllersToRemove.add(key);
      }
    });

    // Remove disposed controllers
    for (final key in controllersToRemove) {
      _controllers.remove(key);
      _registrationOrder.remove(key);
    }

    _activeVideoKey = null;
    notifyListeners();
  }
  
  /// Get the currently active video key
  String? get activeVideoKey => _activeVideoKey;
  
  /// Check if a video is currently active
  bool isVideoActive(String key) => _activeVideoKey == key;

  /// Get current number of active controllers
  int get activeControllerCount => _controllers.length;

  /// Get maximum allowed active controllers
  int get maxActiveControllers => _maxActive;
}
