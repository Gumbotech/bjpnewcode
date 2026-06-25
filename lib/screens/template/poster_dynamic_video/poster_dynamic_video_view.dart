import 'package:flutter/material.dart';
import 'package:bjpnew/global/threeDText.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/animation/animated_element_wrapper.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/poster_dyamic_video_model.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/video/smart_video_player.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/widgets/shaped_image_widget.dart';
import 'package:stacked/stacked.dart';
import 'package:screenshot/screenshot.dart';

class PosterDynamicVideoView extends StackedView<PosterDynamicVideoViewModel> {
  final PosterData posterData;
  final String? name;
  final Future<ImageProvider>? posterImage;
  final VoidCallback? onImageTap;
  final bool premiumStatus;
  final bool editable;
  final ScreenshotController? animController;
  final ScreenshotController? staticController;
  final TemplatesViewModel? templatesViewModel;

  const PosterDynamicVideoView({
    super.key,
    required this.posterData,
    this.posterImage,
    this.animController,
    this.staticController,
    this.templatesViewModel,
    this.onImageTap,
    this.name,
    this.editable = true,
    this.premiumStatus = false,
  });

  @override
  Widget builder(BuildContext context, PosterDynamicVideoViewModel viewModel,
      Widget? child) {
    final poster = posterData;

    return LayoutBuilder(builder: (context, constraints) {
      // 1. Calculate Dimensions - Use new elements structure
      final posterSize = _getPosterSizeFromElements(poster.elements);

      final imageWidth = constraints.maxWidth;
      final imageHeight = imageWidth / (posterSize.width / posterSize.height);

      // 2. Get all elements (excluding posterSize)
      final allEntries = _getAllElements(poster.elements);

      // 3. Separate animated and static elements
      final animatedEntries =
          allEntries.where((e) => e.value.animation != null).toList();

      final staticEntries =
          allEntries.where((e) => e.value.animation == null).toList();

      // Get master animation (first animated element's animation)
      final masterAnimation = animatedEntries.isNotEmpty
          ? animatedEntries.first.value.animation
          : null;

      return SizedBox(
        width: imageWidth,
        height: imageHeight,
        child: ClipRRect(
          child: Stack(
            children: [
              // LAYER 2: GHOST LAYER for screenshot (animated elements in static state)
              if (animController != null && animatedEntries.isNotEmpty)
                IgnorePointer(
                  child: Screenshot(
                    controller: animController!,
                    child: Stack(
                      children: animatedEntries
                          .map((entry) => _buildPositionedWrapper(
                                context,
                                entry,
                                viewModel,
                                posterSize,
                                imageWidth,
                                imageHeight,
                                forceStatic: true,
                              ))
                          .toList(),
                    ),
                  ),
                ),

              // LAYER 1: Background Video / Image fallback
              if (poster.url.isNotEmpty &&
                  (poster.url.endsWith('.mp4') ||
                      poster.url.startsWith('https://video')))
                SmartVideoPlayer(
                  key: ValueKey('${poster.postid} '),
                  videoUrl: poster.url,
                  width: imageWidth,
                  height: imageHeight,
                  fit: BoxFit.cover,
                  onInitialized: (controller) {
                    viewModel.setVideoController(controller);
                  },
                )
              else
                Positioned.fill(
                  child: Image.network(
                    poster.url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey),
                  ),
                ),

              // LAYER 3: VISIBLE STATIC LAYER
              if (staticController != null && staticEntries.isNotEmpty)
                Screenshot(
                  controller: staticController!,
                  child: Stack(
                    children: staticEntries
                        .map((entry) => _buildPositionedWrapper(
                              context,
                              entry,
                              viewModel,
                              posterSize,
                              imageWidth,
                              imageHeight,
                              forceStatic: true,
                            ))
                        .toList(),
                  ),
                ),

              // LAYER 4: VISIBLE ANIMATED LAYER
              Stack(
                children: animatedEntries
                    .map((entry) => _buildPositionedWrapper(
                          context,
                          entry,
                          viewModel,
                          posterSize,
                          imageWidth,
                          imageHeight,
                          forceStatic: false,
                          overrideAnimation: masterAnimation,
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPositionedWrapper(
    BuildContext context,
    MapEntry<String, PosterElement> entry,
    PosterDynamicVideoViewModel viewModel,
    PosterSize posterSize,
    double viewW,
    double viewH, {
    required bool forceStatic,
    ElementAnimation? overrideAnimation,
  }) {
    final element = entry.value;
    final coords = viewModel.elementPositionToBoxCoordinates(
      element.position,
      posterSize.width,
      posterSize.height,
    );
    final scaleX = viewW / posterSize.width;
    final boxWidth =
        ((coords.bottomRightX ?? 0) - (coords.topLeftX ?? 0)) * scaleX;
    final bool shouldWrap = element.style?.textFlow == 'VERTICAL';

    // The actual widget content (Image or Text)
    final content = _buildElementContent(
      context,
      entry.key,
      element,
      viewModel,
      posterSize,
      viewH,
      boxWidth,
    );

    // Apply Animation Wrapper only if NOT in Ghost/Static mode
    final animatedContent = forceStatic
        ? content
        : AnimatedElementWrapper(
            key: ValueKey('${entry.key}_${posterData.postid}'),
            animation: overrideAnimation ?? element.animation,
            videoController: viewModel.videoController,
            child: content,
          );

    // Use the specific positioning logic based on mediaType
    if (element.mediaType == 'IMAGE') {
      return _buildPositionedOverlay(
        coords,
        posterSize.width,
        posterSize.height,
        viewW,
        viewH,
        child: animatedContent,
      );
    } else {
      return _buildPositionedOverlayText(
        coords,
        posterSize.width,
        posterSize.height,
        viewW,
        viewH,
        child: animatedContent,
        shrinkToFit: shouldWrap,
      );
    }
  }

  Widget _buildPositionedOverlay(
    BoxCoordinates coords,
    double referenceWidth,
    double referenceHeight,
    double imageWidth,
    double imageHeight, {
    required Widget child,
  }) {
    final left = coords.topLeftX ?? 0.0;
    final top = coords.topLeftY ?? 0.0;
    final right = coords.bottomRightX ?? left + 100.0;
    final bottom = coords.bottomRightY ?? top + 100.0;

    final scaleX = imageWidth / referenceWidth;
    final scaleY = imageHeight / referenceHeight;

    return Positioned(
      left: left * scaleX,
      top: top * scaleY,
      width: (right - left) * scaleX,
      height: (bottom - top) * scaleY,
      child: child,
    );
  }

  Widget _buildPositionedOverlayText(
    BoxCoordinates coords,
    double referenceWidth,
    double referenceHeight,
    double imageWidth,
    double imageHeight, {
    required Widget child,
    bool shrinkToFit = false,
  }) {
    final left = coords.topLeftX ?? 0.0;
    final top = coords.topLeftY ?? 0.0;
    final right = coords.bottomRightX ?? 0.0;

    final scaleX = imageWidth / referenceWidth;
    final scaleY = imageHeight / referenceHeight;

    final scaledLeft = left * scaleX;
    final scaledTop = top * scaleY;
    final boxWidth = (right - left) * scaleX;
    final centerX = scaledLeft + boxWidth / 2;

    if (shrinkToFit) {
      return Positioned(
        left: scaledLeft,
        top: scaledTop,
        width: boxWidth,
        child: child,
      );
    }

    return Positioned(
      left: 0,
      right: imageWidth - centerX * 2,
      top: scaledTop,
      child: Transform.translate(
        offset: const Offset(-0.5, -0.5),
        child: Align(
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }

  Widget _buildElementContent(
    BuildContext context,
    String key,
    PosterElement element,
    PosterDynamicVideoViewModel viewModel,
    PosterSize posterSize,
    double renderedHeight,
    double boxWidth,
  ) {
    final style = viewModel.getElementStyle(element);
    final fontSize = viewModel.calculateFontSize(
      renderedHeight,
      posterSize.height,
      element.position,
      context,
    );

    Widget content;

    if (element.mediaType == 'IMAGE') {
      // 1. Image Logic (Custom -> Profile -> Placeholder)
      final customImage = viewModel.getCustomImage(key);

      if (key == 'profilePicBox') {
        content = _buildUserImage(viewModel, element.shape);
      } else if (customImage != null) {
        content = ShapedImageWidget(
          image: customImage,
          fit: BoxFit.cover,
          shape: element.shape ?? ElementShape.defaultShape,
        );
      } else if (element.imageUrl != null && element.imageUrl!.isNotEmpty) {
        content = ShapedImageWidget(
          image: NetworkImage(element.imageUrl!),
          fit: BoxFit.cover,
          shape: element.shape ?? ElementShape.defaultShape,
        );
      } else {
        content = _placeholderWidget(fontSize);
      }
    } else {
      // 2. Text Logic
      final bool shouldWrap = element.style?.textFlow == 'VERTICAL';
      final int? maxLines = element.style?.maxLines;
      final text = viewModel.getTextContent(key) ?? element.placeHolder ?? '';

      if (shouldWrap) {
        content = Align(
          alignment: Alignment.topCenter,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: boxWidth,
              child: ThreeDTextWidget(
                text: text,
                fontSize: fontSize * 1.5,
                textColor: style.textColor,
                borderColor: style.borderColor,
                depthOffset: 2,
                maxLines: maxLines ?? 2,
                textAlign: TextAlign.center,
                shadowColor: Colors.grey,
              ),
            ),
          ),
        );
      } else {
        content = Align(
          alignment: Alignment.center,
          child: ThreeDTextWidget(
            text: text,
            fontSize: fontSize * 1.5,
            textColor: style.textColor,
            borderColor: style.borderColor,
            depthOffset: 2,
            maxLines: 1,
            textAlign: TextAlign.center,
            shadowColor: Colors.grey,
          ),
        );
      }
    }

    // 3. Click Handling
    return editable
        ? GestureDetector(
            onTap: () {
              if (key == 'profilePicBox' && onImageTap != null) {
                onImageTap!();
              } else {
                viewModel.onElementTapped(key, element, context);
              }
            },
            behavior: HitTestBehavior.opaque,
            child: content,
          )
        : content;
  }

  Widget _buildUserImage(
    PosterDynamicVideoViewModel viewModel,
    ElementShape? shape,
  ) {
    return InkWell(
      onTap: onImageTap,
      child: FutureBuilder<ImageProvider>(
        future: posterImage,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return ShapedImageWidget(
              image: snapshot.data,
              fit: BoxFit.cover,
              shape: shape ?? ElementShape.defaultShape,
            );
          }
          return ShapedImageWidget(
            image: const AssetImage('Asset/Images/RemoveBackground.jpg'),
            fit: BoxFit.cover,
            shape: shape ?? ElementShape.defaultShape,
          );
        },
      ),
    );
  }

  Widget _placeholderWidget(double fontSize) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white30),
      ),
      child: Center(
        child: Icon(
          Icons.add_a_photo_outlined,
          color: Colors.white70,
          size: fontSize * 0.8,
        ),
      ),
    );
  }

  PosterSize _getPosterSizeFromElements(Map<String, PosterElement>? elements) {
    // Default poster size if elements not available
    const defaultWidth = 1051.0;
    const defaultHeight = 601.0;

    if (elements == null || elements['posterSize'] == null) {
      return PosterSize(defaultWidth, defaultHeight);
    }

    final posterSizeElement = elements['posterSize']!;
    final position = posterSizeElement.position;

    if (position == null) {
      return PosterSize(defaultWidth, defaultHeight);
    }

    final width =
        (position.bottomRightX ?? defaultWidth) - (position.topLeftX ?? 0);
    final height =
        (position.bottomRightY ?? defaultHeight) - (position.topLeftY ?? 0);

    return PosterSize(width, height);
  }

  List<MapEntry<String, PosterElement>> _getAllElements(
      Map<String, PosterElement>? elements) {
    if (elements == null) return [];

    // Exclude 'posterSize' from the list of elements to render
    return elements.entries
        .where((entry) =>
            entry.key != 'posterSize' && entry.value.position != null)
        .toList();
  }

  @override
  PosterDynamicVideoViewModel viewModelBuilder(BuildContext context) =>
      PosterDynamicVideoViewModel();

  @override
  void onViewModelReady(PosterDynamicVideoViewModel viewModel) =>
      viewModel.initialize(
          posterData.postid ?? posterData.url, posterData, templatesViewModel);
}
