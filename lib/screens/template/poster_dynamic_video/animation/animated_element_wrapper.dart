import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:video_player/video_player.dart';

class AnimatedElementWrapper extends StatefulWidget {
  final Widget child;
  final ElementAnimation? animation;
  final CachedVideoPlayerPlusController? videoController;

  const AnimatedElementWrapper({
    super.key,
    required this.child,
    this.animation,
    this.videoController,
  });

  @override
  State<AnimatedElementWrapper> createState() => _AnimatedElementWrapperState();
}

class _AnimatedElementWrapperState extends State<AnimatedElementWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _opacityAnimation;

  bool _isAnimationRunning = false;
  bool _isAnimationComplete = false;

  // Track the previous position to detect loops accurately
  Duration _lastPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) => _attachListener());
  }

  void _initAnimations() {
    final anim = widget.animation;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: anim?.durationMs ?? 800),
    );

    _offsetAnimation = Tween<Offset>(
      begin: Offset(anim?.offset?.fromX ?? 0.0, anim?.offset?.fromY ?? 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _controller, curve: _parseEasing(anim?.easing)));

    _opacityAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  void _attachListener() {
    if (widget.videoController != null) {
      widget.videoController!.addListener(_syncWithVideo);
      _syncWithVideo();
    }
  }

  void _syncWithVideo() {
    if (!mounted) return;
    final vc = widget.videoController;
    if (vc == null) return;

    try {
      if (!vc.value.isInitialized) return;

      final currentPosition = vc.value.position;

      // --- LOOP DETECTION LOGIC ---
      if (currentPosition < _lastPosition) {
        _resetAnimation();
      }
      _lastPosition = currentPosition;

      // --- START LOGIC ---
      final isPlaying = vc.value.isPlaying;
      final hasStartedPlaying = currentPosition.inMilliseconds > 50;

      if (isPlaying &&
          hasStartedPlaying &&
          !_isAnimationRunning &&
          !_isAnimationComplete) {
        _startAnimationSequence();
      }
    } catch (e) {
      // Controller might be disposed, ignore
      debugPrint(
          "AnimatedElementWrapper: Controller sync error (likely disposed): $e");
    }
  }

  void _resetAnimation() {
    if (mounted) {
      _controller.reset();
      setState(() {
        _isAnimationRunning = false;
        _isAnimationComplete = false;
      });
    }
  }

  void _startAnimationSequence() {
    if (_isAnimationRunning || _isAnimationComplete) return;
    _isAnimationRunning = true;

    Future.delayed(Duration(milliseconds: widget.animation?.delayMs ?? 0), () {
      if (mounted) {
        _controller.forward().then((_) {
          _isAnimationRunning = false;
          _isAnimationComplete = true;
        });
      }
    });
  }

  Curve _parseEasing(String? easing) {
    switch (easing) {
      case 'EASE_OUT':
        return Curves.easeOut;
      case 'EASE_IN':
        return Curves.easeIn;
      case 'BOUNCE':
        return Curves.bounceOut;
      default:
        return Curves.easeOutQuad;
    }
  }

  @override
  void didUpdateWidget(AnimatedElementWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoController != widget.videoController) {
      try {
        oldWidget.videoController?.removeListener(_syncWithVideo);
      } catch (_) {}
      _attachListener();
    }
  }

  @override
  void dispose() {
    try {
      widget.videoController?.removeListener(_syncWithVideo);
    } catch (_) {
      // Ignore if controller is already disposed
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacityAnimation.value,
        child: Transform.translate(
          offset: _offsetAnimation.value,
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
