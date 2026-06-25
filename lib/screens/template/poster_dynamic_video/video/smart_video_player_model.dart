import 'dart:async';
import 'dart:io';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:bjpnew/locator/app.locator.dart';
import 'package:bjpnew/service/video_thumbnail_service.dart';
import 'package:stacked/stacked.dart';
import 'package:video_player/video_player.dart' as vp;
import 'package:visibility_detector/visibility_detector.dart';

class SmartVideoPlayerViewModel extends BaseViewModel
    with WidgetsBindingObserver {
  final String videoUrl;
  final Function(dynamic controller)? onInitializedCallback;

  SmartVideoPlayerViewModel({
    required this.videoUrl,
    this.onInitializedCallback,
  });

  final _thumbnailService = locator<VideoThumbnailService>();

  CachedVideoPlayerPlusController? _controller;
  CachedVideoPlayerPlusController? get controller => _controller;

  bool _isVideoInitialized = false;
  bool get isVideoInitialized => _isVideoInitialized;

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  String? _thumbnailPath;
  String? get thumbnailPath => _thumbnailPath;

  bool _isLoadingThumb = true;
  bool get isLoadingThumb => _isLoadingThumb;

  bool _isDisposed = false;

  bool _showIcon = false;
  bool get showIcon => _showIcon;
  Timer? _iconTimer;

  Timer? _debounceTimer;
  bool _isInitializing = false;
  bool _shouldBePlaying = false;

  bool _hasCalledOnInitialized = false;
  bool _isAppBackgrounded = false;

  void initialize() {
    WidgetsBinding.instance.addObserver(this);
    _generateOrLoadThumbnail();
  }

  Future<void> _generateOrLoadThumbnail() async {
    try {
      final path = await _thumbnailService.getThumbnailPath(videoUrl);
      if (!_isDisposed) {
        _thumbnailPath = path;
        _isLoadingThumb = false;
        rebuildUi();
      }
    } catch (e) {
      if (!_isDisposed) {
        _isLoadingThumb = false;
        rebuildUi();
      }
    }
  }

  Future<void> _initializePlayer() async {
    if (_controller != null || _isInitializing || _isDisposed) return;

    _isInitializing = true;
    CachedVideoPlayerPlusController? tempController;

    try {
      final uri = Uri.parse(videoUrl);

      if (videoUrl.startsWith('http')) {
        tempController = CachedVideoPlayerPlusController.networkUrl(
          uri,
          invalidateCacheIfOlderThan: const Duration(days: 7),
        );
      } else {
        tempController = CachedVideoPlayerPlusController.file(
          File(videoUrl),
        );
      }

      await tempController.initialize();

      if (_isDisposed || !_shouldBePlaying || _isAppBackgrounded) {
        await tempController.dispose();
        _isInitializing = false;
        return;
      }

      await tempController.setVolume(_isMuted ? 0.0 : 1.0);
      await tempController.setLooping(true);

      if (!_isAppBackgrounded) {
        await tempController.play();
      }

      if (_isDisposed || !_shouldBePlaying || _isAppBackgrounded) {
        await tempController.dispose();
        _isInitializing = false;
        return;
      }

      _controller = tempController;
      _isVideoInitialized = true;
      _isPlaying = true;
      _isInitializing = false;

      rebuildUi();
      _triggerOnInitialized();
    } catch (e, stackTrace) {
      debugPrint("Video Init Error: $e");
      debugPrintStack(stackTrace: stackTrace);
      await tempController?.dispose();
      _isInitializing = false;
    }
  }

  void _triggerOnInitialized() {
    if (_controller != null &&
        !_hasCalledOnInitialized &&
        onInitializedCallback != null) {
      if (_controller!.value.isInitialized) {
        _hasCalledOnInitialized = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_isDisposed &&
              onInitializedCallback != null &&
              _controller != null) {
            onInitializedCallback!(_controller!);
          }
        });
      } else {
        _controller!.addListener(_initializationListener);
      }
    }
  }

  void _initializationListener() {
    if (_controller != null &&
        _controller!.value.isInitialized &&
        !_hasCalledOnInitialized) {
      _hasCalledOnInitialized = true;
      _controller!.removeListener(_initializationListener);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed && onInitializedCallback != null) {
          onInitializedCallback!(_controller!);
        }
      });
    }
  }

  void onVisibilityChanged(VisibilityInfo info) {
    if (_isDisposed) return;

    final visiblePercentage = info.visibleFraction * 100;

    if (visiblePercentage > 60) {
      _shouldBePlaying = true;

      if (_controller == null && !_isInitializing) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(milliseconds: 300), () {
          if (_shouldBePlaying && !_isDisposed && !_isAppBackgrounded) {
            _initializePlayer();
          }
        });
      } else if (_controller != null && !_isPlaying && !_isAppBackgrounded) {
        _controller!.play();
        _isPlaying = true;
        _hasCalledOnInitialized = false;
        _triggerOnInitialized();
        rebuildUi();
      }
    } else {
      _shouldBePlaying = false;
      _debounceTimer?.cancel();

      if (_controller != null) {
        _disposePlayerInternal();
        rebuildUi();
      }
    }
  }

  void togglePlayPause() {
    if (_controller == null || !_isVideoInitialized) return;

    if (_isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
      if (!_hasCalledOnInitialized) {
        _triggerOnInitialized();
      }
    }
    _isPlaying = !_isPlaying;
    _triggerIconAnimation();
  }

  void pauseVideo() {
    if (_controller == null || !_isVideoInitialized) return;

    if (_isPlaying) {
      _controller!.pause();
      _isPlaying = false;
      _triggerIconAnimation();
    }
  }

  void _triggerIconAnimation() {
    _showIcon = true;
    rebuildUi();
    _iconTimer?.cancel();
    _iconTimer = Timer(const Duration(seconds: 1), () {
      _showIcon = false;
      rebuildUi();
    });
  }

  void toggleMute() {
    if (_controller == null) return;
    _isMuted = !_isMuted;
    _controller!.setVolume(_isMuted ? 0.0 : 1.0);
    rebuildUi();
  }

  void _disposePlayerInternal() {
    if (_controller == null) return;

    final playerToDispose = _controller;
    _controller = null;
    _isVideoInitialized = false;
    _isPlaying = false;
    _showIcon = false;
    _hasCalledOnInitialized = false;

    _iconTimer?.cancel();

    try {
      playerToDispose!.pause().then((_) {
        playerToDispose.dispose();
      });
    } catch (e) {
      debugPrint("Error disposing player: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    VisibilityDetectorController.instance.forget(Key(videoUrl));
    _isDisposed = true;
    _shouldBePlaying = false;
    _debounceTimer?.cancel();
    _iconTimer?.cancel();
    _disposePlayerInternal();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _isAppBackgrounded = true;
      _disposePlayerInternal();
    } else if (state == AppLifecycleState.resumed) {
      _isAppBackgrounded = false;
      if (_shouldBePlaying) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _initializePlayer();
        });
      }
    }
  }
}
