import 'package:bjpnew/utils/utils.dart';
import 'package:flutter/material.dart';
 

import '../screens/template/templates_viewModel.dart';

class FrameWidget extends StatelessWidget {
  final String imageUrl;
  final String backgroundurl;
  final bool isHttp;
  final String postType;
  final TemplatesViewModel viewModel;
  final Widget Function(TemplatesViewModel) userImageBuilder;

  const FrameWidget({
    required this.imageUrl,
    required this.isHttp,
    required this.postType,
    required this.backgroundurl,
    required this.viewModel,
    required this.userImageBuilder,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // If not HTTP or postType is CREATIVE, return image directly
    if (postType == "CREATIVE" || !isHttp) {
      return Utils.cachedNetworkImage(
        context: context,
        imageUrl: imageUrl,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageWidth = constraints.maxWidth;
        final imageHeight = imageWidth; // Square layout for frame

        return SizedBox(
          width: imageWidth,
          height: imageHeight,
          child: Stack(
            children: [
              // Background image (e.g., solid color or design)
              _buildCachedImage(backgroundurl, imageWidth, imageHeight , context),

              // User image overlay positioned inside frame
              Positioned.fill(
                child: userImageBuilder(viewModel),
              ),

              // Frame overlay (e.g., PNG with transparent holes)
              _buildCachedImage(imageUrl, imageWidth, imageHeight,context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCachedImage(String url, double width, double height ,   context ) {
    return Utils.cachedNetworkImage(
      context: context, // Pass context if required by your method
      imageUrl: url,
      // width: width,
      // height: height,
      fit: BoxFit.cover,
    );
  }
}


 