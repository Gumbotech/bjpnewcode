import 'dart:convert';
import 'dart:io';

import 'package:bjpnew/global/primary_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:bjpnew/widgets/status_animation_widget.dart';
import 'package:transparent_image/transparent_image.dart';

String decodeUtf8(String input) {
  try {
    // Decode the UTF-8 encoded string
    List<int> bytes = input.codeUnits;
    return utf8.decode(bytes);
  } catch (e) {
    print("Error decoding UTF-8 string: $e");
    return input; // Return the original input if decoding fails
  }
}

class Utils {
  ImageProvider loadImageP(String? imagePath) {
    if (imagePath != null && imagePath.isNotEmpty) {
      if (imagePath.startsWith('http')) {
        return NetworkImage(imagePath);
      } else {
        File file = File(imagePath);
        if (file.existsSync()) {
          return FileImage(file);
        }
      }
    }
    return const AssetImage('Asset/Images/db_birthday_card.jpeg');
  }

  Widget loadImage(String? imagePath) {
    if (imagePath != null && imagePath.isNotEmpty) {
      if (imagePath.startsWith("http")) {
        return Image.network(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _placeholder(),
        );
      } else {
        File file = File(imagePath);
        if (file.existsSync()) {
          return Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _placeholder(),
          );
        }
      }
    }
    return _placeholder();
  }

  static Color? hexToColor(String? code) {
    if (code == null) return null;
    // Remove leading '#' if present.
    final cleaned = code.replaceFirst('#', '');
    // Add FF as opacity if only RGB.
    final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    return Color(int.parse(hex, radix: 16));
  }

  Widget _placeholder() => const Center(child: Text("Tap to select an image"));

  static bool _isDialogShowing = false;

  /// Show a loading alert dialog
  static void showLoaderDialog(BuildContext context,
      {String message = "Loading..."}) {
    if (_isDialogShowing) return; // Prevent multiple dialogs
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent user from closing it manually
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: EdgeInsets.all(16),
            backgroundColor: Colors.white,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> showSuccessDialog({
    required BuildContext context,
    required String title,
    required String subText,
    VoidCallback? onTap, // Optional onTap callback
  }) async {
    ThemeData themeData = Theme.of(context);
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(16),
          backgroundColor: Colors.white,
          content: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 164,
                  child: const AppStatusIcon.success(size: 72),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 24,
                      fontFamily: 'Mukta',
                      height: 1.2,
                      color: Colors.black87),
                ),
                SizedBox(height: 12),
                Text(
                  subText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      fontFamily: 'Mukta',
                      height: 1.2,
                      color: Colors.black54),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            PrimaryButton(
              isEnabled: true,
              height: 48,
              isLoading: false,
              onTap: () {
                Navigator.pop(context);
                if (onTap != null) {
                  onTap(); // Execute custom action if provided
                }
              },
              label: 'Okay',
              color: themeData.colorScheme.primary,
            ),
          ],
        );
      },
    );
  }

  /// Hide the loading alert dialog
  static void hideLoaderDialog(BuildContext context) {
    if (_isDialogShowing) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShowing = false;
    }
  }

  static Widget cachedNetworkImage({
    required BuildContext context,
    required String imageUrl,
    double? aspectRatio,
    bool isBirthDay = false,
    double birthDayAspectRatio = 0.56,
    double normalAspectRatio = 1.0,
    BoxFit fit = BoxFit.cover,
    Duration fadeInDuration = const Duration(milliseconds: 300),
    Widget? errorWidget,
    double cacheMultiplier = 2.0,
  }) {
    final calculatedAspectRatio =
        aspectRatio ?? (isBirthDay ? birthDayAspectRatio : normalAspectRatio);

    final width = MediaQuery.of(context).size.width * cacheMultiplier;
    final height = width * (isBirthDay ? birthDayAspectRatio : 1.0);

    return AspectRatio(
      aspectRatio: calculatedAspectRatio,
      child: isBirthDay
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              fit: fit,
              placeholder: (context, url) => Image.memory(
                kTransparentImage,
                fit: fit,
              ),
              fadeInDuration: fadeInDuration,
              errorWidget: (context, url, error) {
                return _defaultErrorWidget(context, url, error);
              },
            )
          : CachedNetworkImage(
              imageUrl: imageUrl,
              fit: fit,
              placeholder: (context, url) => Image.memory(
                kTransparentImage,
                fit: fit,
              ),
              fadeInDuration: fadeInDuration,
              memCacheWidth: width.round(),
              memCacheHeight: height.round(),
              maxWidthDiskCache: width.round(),
              maxHeightDiskCache: height.round(),
              errorWidget: (context, url, error) {
                return _defaultErrorWidget(context, url, error);
              },
            ),
    );
  }

  static Widget _defaultErrorWidget(
      BuildContext context, String url, dynamic error) {
    return Container(
      color: Colors.grey[300],
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image,
        size: 48,
        color: Colors.grey[700],
      ),
    );
  }
}
