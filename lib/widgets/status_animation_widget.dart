// DesignBoxConsulting (bjpnewcode)
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppStatusKind {
  alert,
  error,
  success,
  processing,
  notificationBell,
  celebration,
  rating,
  premium,
}

/// Native Flutter replacement for bundled Lottie/GIF status animations.
class AppStatusIcon extends StatefulWidget {
  final AppStatusKind kind;
  final double size;
  final Color? color;

  const AppStatusIcon({
    Key? key,
    required this.kind,
    this.size = 64,
    this.color,
  }) : super(key: key);

  const AppStatusIcon.alert({Key? key, this.size = 64, this.color})
      : kind = AppStatusKind.alert,
        super(key: key);

  const AppStatusIcon.error({Key? key, this.size = 64, this.color})
      : kind = AppStatusKind.error,
        super(key: key);

  const AppStatusIcon.success({Key? key, this.size = 64, this.color})
      : kind = AppStatusKind.success,
        super(key: key);

  const AppStatusIcon.processing({Key? key, this.size = 48, this.color})
      : kind = AppStatusKind.processing,
        super(key: key);

  const AppStatusIcon.notificationBell({Key? key, this.size = 36, this.color})
      : kind = AppStatusKind.notificationBell,
        super(key: key);

  const AppStatusIcon.celebration({Key? key, this.size = 64, this.color})
      : kind = AppStatusKind.celebration,
        super(key: key);

  const AppStatusIcon.rating({Key? key, this.size = 72, this.color})
      : kind = AppStatusKind.rating,
        super(key: key);

  const AppStatusIcon.premium({Key? key, this.size = 64, this.color})
      : kind = AppStatusKind.premium,
        super(key: key);

  @override
  State<AppStatusIcon> createState() => _AppStatusIconState();
}

class _AppStatusIconState extends State<AppStatusIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kind == AppStatusKind.processing) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: widget.color ?? Theme.of(context).colorScheme.primary,
        ),
      );
    }

    IconData icon;
    Color defaultColor;
    switch (widget.kind) {
      case AppStatusKind.alert:
        icon = LucideIcons.triangleAlert;
        defaultColor = const Color(0xFFF59E0B);
        break;
      case AppStatusKind.error:
        icon = LucideIcons.circleX;
        defaultColor = const Color(0xFFEF4444);
        break;
      case AppStatusKind.success:
        icon = LucideIcons.circleCheck;
        defaultColor = const Color(0xFF22C55E);
        break;
      case AppStatusKind.notificationBell:
        icon = LucideIcons.bellRing;
        defaultColor = const Color(0xFFF97316);
        break;
      case AppStatusKind.celebration:
        icon = LucideIcons.partyPopper;
        defaultColor = const Color(0xFFEC4899);
        break;
      case AppStatusKind.rating:
        icon = LucideIcons.star;
        defaultColor = const Color(0xFFFBBF24);
        break;
      case AppStatusKind.premium:
        icon = LucideIcons.crown;
        defaultColor = const Color(0xFFF59E0B);
        break;
      case AppStatusKind.processing:
        icon = LucideIcons.loader;
        defaultColor = Colors.blue;
        break;
    }

    final effectiveColor = widget.color ?? defaultColor;

    return ScaleTransition(
      scale: Tween<double>(begin: 0.94, end: 1.04).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: effectiveColor.withOpacity(0.14),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: widget.size * 0.56, color: effectiveColor),
      ),
    );
  }
}
