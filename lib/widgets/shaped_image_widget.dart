import 'package:flutter/material.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';

class ShapedImageWidget extends StatelessWidget {
  // Keep image optional now to support a direct child
  final ImageProvider? image;
  final Widget? child; // New parameter
  final ElementShape shape;
  final double borderRadius;
  final BoxFit fit;

  const ShapedImageWidget({
    super.key,
    this.image,
    this.child,
    this.shape = ElementShape.defaultShape,
    this.borderRadius = 12.0,
    this.fit = BoxFit.cover,
  }) : assert(image != null || child != null,
            'Either image or child must be provided');

  @override
  Widget build(BuildContext context) {
    // Determine the base content: Use the child if passed, otherwise create the Image
    Widget currentContent = child ?? Image(image: image!, fit: fit);

    // Apply Soft Edge Mask if needed
    if (shape == ElementShape.softCircular) {
      currentContent = ShaderMask(
        shaderCallback: (rect) {
          return const RadialGradient(
            center: Alignment.center,
            radius: 0.52,
            colors: [Colors.black, Colors.black, Colors.transparent],
            stops: [0.5, 0.7, 1.0],
          ).createShader(rect);
        },
        blendMode: BlendMode.dstIn,
        child: currentContent,
      );
    }

    if (shape == ElementShape.softRectangular) {
      currentContent = ShaderMask(
        shaderCallback: (rect) {
          return const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.black,
              Colors.transparent,
            ],
            stops: [0.0, 0.75, 1.0],
          ).createShader(rect);
        },
        blendMode: BlendMode.dstIn,
        child: currentContent,
      );
    }

    // Apply Clipping based on shape
    switch (shape) {
      case ElementShape.circular:
      case ElementShape.softCircular:
        return Container(
          decoration: const BoxDecoration(shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          child: currentContent,
        );

      case ElementShape.softRectangular:
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: currentContent,
        );

      case ElementShape.defaultShape:
        return currentContent;
    }
  }
}
