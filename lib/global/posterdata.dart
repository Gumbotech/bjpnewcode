import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/utils/utils.dart';
import 'package:flutter/material.dart';
 

class PosterWidget extends StatelessWidget {
  final String imageUrl;
  final bool isHttp;
  final String postType;
  final Map<String, dynamic> coordinates;
  final TemplatesViewModel viewModel;
  final Widget Function(TemplatesViewModel) userImageBuilder;

  const PosterWidget({
    required this.imageUrl,
    required this.isHttp,
    required this.postType,
    required this.coordinates,
    required this.viewModel,
    required this.userImageBuilder,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (postType == "CREATIVE" || !isHttp) {
      return Utils.cachedNetworkImage(
        context: context,
        imageUrl: imageUrl,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Get poster dimensions from coordinates
        final posterSize = coordinates['posterSize'] ?? {};
        final posterWidth =
            (posterSize['bottomRightX'] as num?)?.toDouble() ?? 1051.0;
        final posterHeight =
            (posterSize['bottomRightY'] as num?)?.toDouble() ?? 601.0;
        final aspectRatio = posterWidth / posterHeight;

        // Calculate image dimensions while maintaining aspect ratio
        final maxWidth = constraints.maxWidth;
        final imageWidth = maxWidth;
        final imageHeight = imageWidth / aspectRatio;

        // Get name box dimensions
        final nameBox = coordinates['nameBox'] ?? {};
        final nameBoxHeight =
            ((nameBox['bottomRightY'] as num?)?.toDouble() ?? 270.0) -
                ((nameBox['topLeftY'] as num?)?.toDouble() ?? 222.0);

        // Calculate optimal font size based on name box height (70% of height)
        final baseFontSize = nameBoxHeight * 0.7 * (imageHeight / posterHeight);

        // Adjust for device text scaling
        final textScalingFactor =
            MediaQuery.of(context).textScaleFactor.clamp(0.85, 1.15);
        final scaledFontSize = baseFontSize * textScalingFactor;

        return SizedBox(
          width: imageWidth,
          height: imageHeight,
          child: Stack(
            children: [
              // Background poster image
              Image.network(
                imageUrl,
                width: imageWidth,
                height: imageHeight,
                fit: BoxFit.cover,
              ),

              // Profile picture overlay
              _buildPositionedOverlay(
                coordinates['profilePicBox'] ?? {},
                posterWidth,
                posterHeight,
                imageWidth,
                imageHeight,
                child: userImageBuilder(viewModel),
              ),

              _buildPositionedOverlay(
                nameBox,
                posterWidth,
                posterHeight,
                imageWidth,
                imageHeight,
                child: Align(
                  alignment: const Alignment(-0.3, 0), // Center of left half
                  child: Text(
                    viewModel.userDetails[0],
                    style: TextStyle(
                      fontSize: scaledFontSize * 1.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),

              // Name text overlay - Fixed version
              // _buildPositionedOverlay(
              //   nameBox,
              //   posterWidth,
              //   posterHeight,
              //   imageWidth,
              //   imageHeight,
              //   child: Container(
              //     alignment: Alignment.bottomCenter,
              //     margin: EdgeInsets.only(top: 10.0),
              //     child: SizedBox(
              //       width: ((nameBox['bottomRightX'] as num?)?.toDouble() ??
              //               972.0) -
              //           ((nameBox['topLeftX'] as num?)?.toDouble() ?? 568.0) *
              //               (imageWidth / posterWidth),
              //       child: SizedBox(
              //         // fit: BoxFit.fitWidth,
              //         // alignment: Alignment.centerLeft,
              //         child: Center(
              //           child: Text(
              //             viewModel.userDetails[0],
              //             style: TextStyle(
              //               fontSize: scaledFontSize,
              //               fontWeight: FontWeight.bold,
              //               color: Colors.black,
              //             ),
              //             maxLines: 1,
              //             overflow: TextOverflow.visible,
              //           ),
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPositionedOverlay(
      Map<String, dynamic> coords,
      double referenceWidth,
      double referenceHeight,
      double imageWidth,
      double imageHeight,
      {required Widget child}) {
    final left = (coords['topLeftX'] as num?)?.toDouble() ?? 0.0;
    final top = (coords['topLeftY'] as num?)?.toDouble() ?? 0.0;
    final right = (coords['bottomRightX'] as num?)?.toDouble() ?? left + 100.0;
    final bottom = (coords['bottomRightY'] as num?)?.toDouble() ?? top + 100.0;

    // Calculate scaling factors
    final scaleX = imageWidth / referenceWidth;
    final scaleY = imageHeight / referenceHeight;

    // Calculate position and size
    final scaledLeft = left * scaleX;
    final scaledTop = top * scaleY;
    final scaledWidth = (right - left) * scaleX;
    final scaledHeight = (bottom - top) * scaleY;

    return Positioned(
      left: scaledLeft,
      top: scaledTop,
      width: scaledWidth,
      height: scaledHeight,
      child: child,
    );
  }
}
