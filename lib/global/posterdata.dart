import 'package:bjpnew/global/threeDText.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/utils/utils.dart';
import 'package:bjpnew/widgets/shaped_image_widget.dart';
import 'package:flutter/material.dart';

class PosterWidget extends StatelessWidget {
  final String imageUrl;
  final bool isHttp;
  final String postType;
  final String? userName;
  final PosterData? posterData;
  final Map<String, dynamic> coordinates;
  final TemplatesViewModel viewModel;
  final Widget Function(TemplatesViewModel) userImageBuilder;
  final VoidCallback? onTextTap;

  const PosterWidget({
    required this.imageUrl,
    required this.isHttp,
    required this.postType,
    this.userName,
    required this.coordinates,
    required this.viewModel,
    this.posterData,
    this.onTextTap,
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

    final profilePicElement = posterData?.elements?['profilePicBox'];
    final selectedShape = profilePicElement?.shape ?? ElementShape.defaultShape;

    return LayoutBuilder(
      builder: (context, constraints) {
        final posterSize = coordinates['posterSize'] ?? {};
        final posterWidth =
            (posterSize['bottomRightX'] as num?)?.toDouble() ?? 1051.0;
        final posterHeight =
            (posterSize['bottomRightY'] as num?)?.toDouble() ?? 601.0;
        final aspectRatio = posterWidth / posterHeight;

        final maxWidth = constraints.maxWidth;
        final imageWidth = maxWidth;
        final imageHeight = imageWidth / aspectRatio;

        final Map<String, dynamic> nameBox = coordinates['nameBox'] ?? {};
        final nameBoxHeight =
            ((nameBox['bottomRightY'] as num?)?.toDouble() ?? 270.0) -
                ((nameBox['topLeftY'] as num?)?.toDouble() ?? 222.0);

        final baseFontSize = nameBoxHeight * 1 * (imageHeight / posterHeight);

        final textScalingFactor =
            MediaQuery.of(context).textScaleFactor.clamp(0.85, 1.15);
        final scaledFontSize = baseFontSize * textScalingFactor;

        final nameBoxStyle = coordinates['nameBoxStyle'] ?? {};
        final bool shouldWrap = nameBoxStyle['textFlow'] == 'VERTICAL';
        final int maxLines = (nameBoxStyle['maxLines'] as num?)?.toInt() ?? 1;
        final fontColorHex = (nameBoxStyle['fontColor'] as String?);
        final borderColorHex = (nameBoxStyle['borderColor'] as String?);

        final textColor = Utils.hexToColor(fontColorHex) ?? Colors.black;
        final borderColor = Utils.hexToColor(borderColorHex) ?? Colors.white;

        Widget textContent;
        if (shouldWrap) {
          textContent = Align(
            alignment: Alignment.topCenter,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: GestureDetector(
                onTap: onTextTap,
                child: SizedBox(
                  width: imageWidth *
                      (((nameBox['bottomRightX'] ?? 0) -
                              (nameBox['topLeftX'] ?? 0)) /
                          posterWidth),
                  child: ThreeDTextWidget(
                    text: userName ?? viewModel.userDetails[0],
                    depthOffset: 2,
                    maxLines: maxLines,
                    fontSize: scaledFontSize * 1.5,
                    textColor: textColor,
                    borderColor: borderColor,
                    textAlign: TextAlign.center,
                    shadowColor: Colors.grey,
                  ),
                ),
              ),
            ),
          );
        } else {
          textContent = Align(
            // alignment: const Alignment(-0.05, 0),
            child: GestureDetector(
              onTap: onTextTap,
              child: ThreeDTextWidget(
                text: userName ?? viewModel.userDetails[0],
                depthOffset: 2,
                maxLines: 1,
                fontSize: scaledFontSize * 1.5,
                textColor: textColor,
                borderColor: borderColor,
                shadowColor: Colors.grey,
              ),
            ),
          );
        }

        return SizedBox(
          width: imageWidth,
          height: imageHeight,
          child: Stack(
            children: [
              Image.network(
                imageUrl,
                width: imageWidth,
                height: imageHeight,
                fit: BoxFit.cover,
              ),

              _buildPositionedOverlay(
                coordinates['profilePicBox'] ?? {},
                posterWidth,
                posterHeight,
                imageWidth,
                imageHeight,
                child: ShapedImageWidget(
                  shape: selectedShape,
                  fit: BoxFit.cover,
                  child: userImageBuilder(viewModel),
                ),
              ),

              _buildPositionedOverlayText(
                nameBox,
                posterWidth,
                posterHeight,
                imageWidth,
                imageHeight,
                shrinkToFit: shouldWrap,
                child: textContent,
              ),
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

    final scaleX = imageWidth / referenceWidth;
    final scaleY = imageHeight / referenceHeight;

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

  Widget _buildPositionedOverlayText(
    Map<String, dynamic> coords,
    double referenceWidth,
    double referenceHeight,
    double imageWidth,
    double imageHeight, {
    required Widget child,
    bool shrinkToFit = false,
  }) {
    final left = (coords['topLeftX'] as num?)?.toDouble() ?? 0.0;
    final top = (coords['topLeftY'] as num?)?.toDouble() ?? 0.0;
    final right = (coords['bottomRightX'] as num?)?.toDouble() ?? 0.0;
    final bottom = (coords['bottomRightY'] as num?)?.toDouble() ?? 0.0;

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
}
