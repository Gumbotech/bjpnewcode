import 'dart:async';
import 'package:flutter/material.dart';
import 'package:bjpnew/screens/premium-screen-mvvm/phonepe_premiumview.dart';
import 'package:video_player/video_player.dart';
import 'package:bjpnew/services/video_controller_manager.dart';
import 'package:visibility_detector/visibility_detector.dart';

class TemplateVideo extends StatefulWidget {
  final String videoUrl;
  final bool premiumStatus;
  final bool showCTA;
  final VoidCallback? onVideoAdded;

  TemplateVideo({
    Key? key,
    required this.videoUrl,
    required this.premiumStatus,
    required this.showCTA,
    this.onVideoAdded,
  }) : super(key: key);

  @override
  _TemplateVideoState createState() => _TemplateVideoState();
}

class _TemplateVideoState extends State<TemplateVideo>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late VideoPlayerController _controller;
  final VideoControllerManager _videoManager = VideoControllerManager();
  late String _videoKey;
  bool _isInitialized = false;
  bool _showPlayPauseButton = false;
  Timer? _buttonTimer;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _videoKey = widget.videoUrl;

    try {
      // Check if this controller was previously disposed
      if (_videoManager.isControllerDisposed(_videoKey)) {
        //debugPrint('Controller $_videoKey was previously disposed, creating new one');
      }

      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));

      // Register this controller with the manager
      _videoManager.registerController(_videoKey, _controller);

      // Initialize video for both premium and non-premium users
      _initializeVideoPlayer();
    } catch (error, stackTrace) {
      debugPrint('stacktrace:$stackTrace');
      debugPrint(
          "Error creating VideoPlayerController for ${widget.videoUrl}: $error");
    }
  }

  void _initializeVideoPlayer() {
    try {
      _controller.initialize().then((_) {
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
          _controller.setLooping(true);
          // Check and set video orientation after initialization
          // _checkVideoOrientation();
          // Don't automatically play - let the visibility detector handle this
        }
      }).catchError((error) {
        //debugPrint("Video player initialization error for ${widget.videoUrl}: $error");
        if (mounted) {
          setState(() {
            _isInitialized = false;
          });
        }
      });
    } catch (error) {
      //debugPrint("Video player setup error for ${widget.videoUrl}: $error");
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;

    // Cancel any active timer
    _buttonTimer?.cancel();

    // Unregister this controller when disposed
    _videoManager.unregisterController(_videoKey);
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_isDisposed) return;

    try {
      // If controller was disposed, recreate it
      if (_videoManager.isControllerDisposed(_videoKey)) {
        //debugPrint('Controller $_videoKey was disposed, recreating for manual play/pause');
        _controller =
            VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
        _videoManager.registerController(_videoKey, _controller);
        _initializeVideoPlayer();
        return; // Wait for initialization before playing
      }

      // Show the play/pause button
      setState(() {
        _showPlayPauseButton = true;
      });

      // Cancel any existing timer
      _buttonTimer?.cancel();

      // Set a timer to hide the button after 1 second
      _buttonTimer = Timer(Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            _showPlayPauseButton = false;
          });
        }
      });

      // Toggle play/pause
      if (!_isDisposed &&
          !_videoManager.isControllerDisposed(_videoKey) &&
          _controller.value.isPlaying) {
        _controller.pause();
      } else if (!_isDisposed &&
          !_videoManager.isControllerDisposed(_videoKey)) {
        // When manually playing, set this as the active video
        _videoManager.setActiveVideo(_videoKey);
        _controller.play();
      }
    } catch (e, stackTrace) {
      debugPrint('stacktrace:$stackTrace');
      debugPrint('Error in _togglePlayPause for $_videoKey: $e');
    }
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    if (!mounted || _isDisposed) return;
    try {
      final visiblePercentage = info.visibleFraction * 100;
      final isVisible = visiblePercentage >= 70;

      // -----------------------------------------------------------
      // NEW: if this item became visible but its controller was
      // disposed, spin up a fresh one and register it again.
      // -----------------------------------------------------------
      if (isVisible && _videoManager.isControllerDisposed(_videoKey)) {
        //debugPrint('Controller $_videoKey was disposed, recreating for visible video');
        _controller =
            VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
        _videoManager.registerController(_videoKey, _controller);
        _initializeVideoPlayer(); // sets _isInitialized=true
        return; // wait for initialization first
      }
      // -----------------------------------------------------------

      if (!_isInitialized || _videoManager.isControllerDisposed(_videoKey))
        return;

      // try {
      // Check if controller is disposed before using it
      if (_controller.value.hasError) {
        //debugPrint('Controller has error for $_videoKey, skipping visibility change');
        return;
      }

      if (isVisible) {
        // When this video becomes visible, set it as the active video
        _videoManager.setActiveVideo(_videoKey);
        if (!_isDisposed &&
            !_videoManager.isControllerDisposed(_videoKey) &&
            !_controller.value.isPlaying) {
          _controller.play();
          if (mounted) {
            setState(() {});
          }
        }
      } else if (!_isDisposed &&
          !_videoManager.isControllerDisposed(_videoKey) &&
          _controller.value.isPlaying) {
        // Pause when no longer visible
        _controller.pause();
        if (mounted) {
          setState(() {
            // Hide the play/pause button when scrolling away
            if (_showPlayPauseButton) {
              _showPlayPauseButton = false;
              _buttonTimer?.cancel();
            }
          });
        }
      }
    } catch (e, stackTrace) {
      debugPrint('stacktrace:$stackTrace');
      debugPrint('Error in _handleVisibilityChanged for $_videoKey: $e');
      // If controller is disposed, unregister it from the manager
      if (e.toString().contains('disposed')) {
        _videoManager.unregisterController(_videoKey);
      }
    }
  }

  void _showPurchaseDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          title: Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Premium Required",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            "You can watch this video, but sharing and downloading features require a premium subscription.",
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PremiumView(
                      issharewithphoto: true,
                      imageUrl: widget.videoUrl,
                      isPoster: !widget.videoUrl.startsWith('https://video'),
                      isTestUser: false,
                      isBirthday: false,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Colors.orange,
              ),
              icon: Icon(
                Icons.star,
                size: 20,
                color: Colors.white,
              ),
              label: Text(
                "Upgrade to Premium",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey[700]),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return VisibilityDetector(
      key: Key('video-${widget.videoUrl}'),
      onVisibilityChanged: _handleVisibilityChanged,
      child: Container(
        // padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            // Both premium and non-premium users can play/pause videos
            _isInitialized && !_videoManager.isControllerDisposed(_videoKey)
                ? _controller.value.hasError
                    ? AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          color: Colors.black,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: Colors.white,
                                  size: 48,
                                ) ,
                                SizedBox(height: 8),
                                Text(
                                  'Video Error',
                                  style: TextStyle(color: Colors.white),
                                ),
                                if (_controller.value.errorDescription != null)
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      _controller.value.errorDescription!,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : GestureDetector(
                        onTap: _togglePlayPause,
                        child: AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              VideoPlayer(_controller),
                              // Show play/pause button overlay temporarily when tapped
                              if (_showPlayPauseButton)
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(100),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _controller.value.isPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 50,
                                  ),
                                ),
                              // Show lock icon for non-premium users (sharing restriction indicator)
                              if (!widget.premiumStatus)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap:
                                        _showPurchaseDialog, // Show popup on tap
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(150),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.lock,
                                          size: 24, color: Colors.white),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                : AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
            widget.showCTA && widget.premiumStatus
                ? ElevatedButton(
                    onPressed: () {
                      // Implement your CTA action here
                    },
                    child: Text("Call to Action"),
                  )
                : SizedBox(), // Conditionally show the CTA button
          ],
        ),
      ),
    );
  }
}
