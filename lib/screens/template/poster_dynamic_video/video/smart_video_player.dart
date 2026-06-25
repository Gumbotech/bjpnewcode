import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/video/smart_video_player_model.dart';
import 'package:stacked/stacked.dart';
import 'package:visibility_detector/visibility_detector.dart';

class SmartVideoPlayer extends StackedView<SmartVideoPlayerViewModel> {
  final String videoUrl;
  final double width;
  final double? height;
  final VoidCallback? onTap;
  final bool showSkeletonLoading;
  final Function(dynamic controller)? onInitialized;
  final BoxFit fit;

  const SmartVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.width,
    this.onTap,
    this.height,
    this.showSkeletonLoading = true,
    this.onInitialized,
    this.fit = BoxFit.contain,
  });

  @override
  Widget builder(
    BuildContext context,
    SmartVideoPlayerViewModel viewModel,
    Widget? child,
  ) {
    return VisibilityDetector(
      key: key ?? Key(videoUrl),
      onVisibilityChanged: viewModel.onVisibilityChanged,
      child: GestureDetector(
        onTap: viewModel.togglePlayPause,
        child: Container(
          width: width,
          height: height,
          color: Colors.black,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (viewModel.isVideoInitialized && viewModel.controller != null)
                SizedBox(
                  height: height,
                  width: width,
                  child: FittedBox(
                    fit: fit,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: viewModel.controller!.value.size.width,
                      height: viewModel.controller!.value.size.height,
                      child: CachedVideoPlayerPlus(viewModel.controller!),
                    ),
                  ),
                )
              else if (viewModel.thumbnailPath != null)
                Container(
                  width: width,
                  height: height,
                  color: Colors.black,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image(
                        image: FileImage(File(viewModel.thumbnailPath!)),
                        width: width,
                        height: height,
                        fit: fit,
                        frameBuilder: (BuildContext context, Widget child,
                            int? frame, bool wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded || frame != null) {
                            return child;
                          }
                          return Container(
                            width: width,
                            height: height,
                            color: Colors.black,
                          );
                        },
                      ),
                      const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                    width: width,
                    height: width + 170,
                    child: const Center(
                        child: CircularProgressIndicator(
                      color: Colors.white,
                    ))),

              if (viewModel.isVideoInitialized &&
                  viewModel.controller != null) ...[
                IgnorePointer(
                  ignoring: !viewModel.showIcon,
                  child: AnimatedOpacity(
                    opacity: viewModel.showIcon ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Center(
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        radius: 25,
                        child: Icon(
                          viewModel.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white.withOpacity(0.8),
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  SmartVideoPlayerViewModel viewModelBuilder(BuildContext context) {
    return SmartVideoPlayerViewModel(
      videoUrl: videoUrl,
      onInitializedCallback: onInitialized,
    );
  }

  @override
  void onViewModelReady(SmartVideoPlayerViewModel viewModel) {
    viewModel.initialize();
  }

  @override
  bool get reactive => true;
}
