import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:media_scanner/media_scanner.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DownloadShareImage {
  final ScreenshotController? controller;

  const DownloadShareImage({Key? key, this.controller});

  Future<void> shareScreenshot() async {
    final imageFile = await controller?.capture(pixelRatio: 3);
    //   if (imageFile == null) return;

    // final imageFileSize = await imageFile.length;

    // if (imageFileSize > 200 * 1024) {
    //   final compressedImageFile = await compressImage(imageFile);

    //   if (compressedImageFile != null) {
    //     // Use the compressed image file here
    //     print('Compressed Image Path: ${compressedImageFile }');
    Uint8List? imageInUnit8List = imageFile; // store unit8List image here ;
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    File file = await File('$path/image.png').create();
    file.writeAsBytesSync(imageInUnit8List!);
    Share.shareXFiles(
      [XFile('$path/image.png')],
    );
    //   } else {
    //     print('Failed to compress the image');
    //   }
    // } else {
    //   // Image is already within the size limit
    //   print('Image size is already under 200KB');
    // }
  }

  Future<Uint8List?> compressImage(Uint8List imageBytes) async {
    final int targetSizeInKB = 200;
    final int targetSizeInBytes = targetSizeInKB * 1024;

    // Create a temporary file to hold the image
    final tempDir = await getTemporaryDirectory();
    final tempImageFile = File('${tempDir.path}/temp_image.jpg');
    await tempImageFile.writeAsBytes(imageBytes);

    int quality = 100;
    List<int>? compressedBytes;

    do {
      compressedBytes = await FlutterImageCompress.compressWithFile(
        tempImageFile.absolute.path,
        quality: quality,
      );
      quality -= 10;
    } while (compressedBytes != null &&
        compressedBytes.length > targetSizeInBytes &&
        quality > 0);

    // Clean up the temporary file
    await tempImageFile.delete();

    if (compressedBytes == null) {
      return null;
    }

    return Uint8List.fromList(compressedBytes);
  }

  Future<void> shareIDCard() async {
    final imageFile = await controller?.capture(pixelRatio: 3);
    Uint8List? imageInUnit8List = imageFile; // store unit8List image here ;
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    File file = await File('$path/image.png').create();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // Convert map to JSON string

    var text = await prefs.getString('stateline2');
    file.writeAsBytesSync(imageInUnit8List!);
    Share.shareXFiles([XFile('$path/image.png')],
        text:
            '$text \n App Link: https://play.google.com/store/apps/details?id=com.postersforb.BB');
  }

  Future<void> downloadPremiumScreenshot() async {
    final imageFile = await controller?.capture(pixelRatio: 3);
    //    if (imageFile == null) return;

    // final imageFileSize = await imageFile.length;

    // if (imageFileSize > 200 * 1024) {
    //   final compressedImageFile = await compressImage(imageFile);

    //   if (compressedImageFile != null) {
    //     // Use the compressed image file here
    //     print('Compressed Image Path: ${compressedImageFile }');
    Uint8List? imageInUnit8List = imageFile; // store unit8List image here ;
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    File file = await File('$path/image.png').create();
    file.writeAsBytesSync(imageInUnit8List!);
    OpenFilex.open(file.path);

    //   } else {
    //     print('Failed to compress the image');
    //   }
    // } else {
    //   // Image is already within the size limit
    //   print('Image size is already under 200KB');
    // }
  }

  void shareVideos(String videoPath) async {
    final file = File(videoPath);
    if (await file.exists()) {
      Share.shareFiles([videoPath], text: 'Check out this video!');
    } else {
      print("Error: Video file not found at $videoPath");
    }
  }

  Future<void> shareVideo(String videoUrl) async {
    final url = Uri.parse(videoUrl);
    final response = await http.get(url);
    final bytes = response.bodyBytes;
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    // File file = await File('$path/video.mp4').create();
    File file = await File('$path/video.mp4').create();
    file.writeAsBytesSync(bytes);
    await Share.shareXFiles(
      [XFile('$path/video.mp4')],
      text: 'Check out this video!',
    );
  }

  Future<void> nonPremiumShare({required String imageUrl}) async {
    String? urlImage = imageUrl;
    final url = Uri.parse(urlImage);
    final response = await http.get(url);
    final bytes = response.bodyBytes;
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    File file = await File('$path/image.jpg').create();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var textlist = await prefs.getString('shareLink');

    file.writeAsBytesSync(bytes);
    await Share.shareXFiles([XFile('$path/image.jpg')],
        text: 'अभी डाउनलोड करें: $textlist');
  }

  Future<void> shareWithoutPhoto({required String imageUrl}) async {
    try {
      // Check if it's a video URL
      if (imageUrl.startsWith('https://video')) {
        await shareVideoWithoutOverlay(imageUrl: imageUrl);
        return;
      }
      File file;

      // Check if the image is a local file path
      if (imageUrl.startsWith('http')) {
        // It's a network image – download it
        final url = Uri.parse(imageUrl);
        final response = await http.get(url);
        final bytes = response.bodyBytes;
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/image.jpg';

        file = File(path)..writeAsBytesSync(bytes);
      } else {
        // It's a local file – directly use it
        file = File(imageUrl);
        if (!file.existsSync()) {
          throw Exception('File does not exist at $imageUrl');
        }
      }

      // Share the image file
      await Share.shareXFiles([XFile(file.path)]);
      print('Successfully shared image.');
    } catch (e) {
      print('Error sharing image: $e');
      rethrow;
    }
  }

  // Future<void> nonPremiumShare({required String imageUrl}) async {

  //    final byteData = await rootBundle.load(imageUrl);

  // // Step 2: Write the image to a temporary file
  // final tempDir = await getTemporaryDirectory();
  // final file = File('${tempDir.path}/share_image.jpeg');
  // await file.writeAsBytes(byteData.buffer.asUint8List());

  // // Step 3: Get the share link from SharedPreferences
  // final SharedPreferences prefs = await SharedPreferences.getInstance();
  // var textlist = prefs.getString('shareLink')??"https://play.google.com/store/apps/details?id=com.postersforb.BB";

  // // Step 4: Share the file
  // await Share.shareXFiles(
  //   [XFile(file.path)],  // Share the image file
  //   text: 'अपने फोटो के साथ अपनी पार्टी का दैनिक पोस्टर पायें अभी ऐप डाउनलोड करें: $textlist', // Add the text
  // );
  //   // print(imageUrl) ;
  //   // String? urlImage = imageUrl;
  //   // final url = Uri.parse(urlImage);
  //   // final response = await http.get(url);
  //   // final bytes = response.bodyBytes;
  //   // final tempDir = await getTemporaryDirectory();
  //   // final path = tempDir.path;
  //   // File file = await File('$path/image.jpg').create();
  //   // file.writeAsBytesSync(bytes);
  //   // final SharedPreferences prefs =
  //   //                     await SharedPreferences.getInstance();
  //   //                 var textlist = await prefs.getString('shareLink');
  //   //                 print(textlist);

  //   // await Share.shareXFiles([XFile('$path/image.jpg')],
  //   //     text:
  //   //         'अभी डाउनलोड करें: ${textlist}');
  // }

  /// Share video without overlay when imageUrl starts with "https://video"
  Future<void> shareVideoWithoutOverlay({required String imageUrl}) async {
    try {
      print('Starting video share without overlay: $imageUrl');

      final url = Uri.parse(imageUrl);
      final response = await http.get(url);
      final bytes = response.bodyBytes;
      final tempDir = await getTemporaryDirectory();
      final path = tempDir.path;
      File file = await File('$path/video.mp4').create();

      file.writeAsBytesSync(bytes);
      await Share.shareXFiles(
        [XFile('$path/video.mp4')],
        text: 'Check out this video!',
      );

      print('Successfully shared video without overlay');
    } catch (e) {
      print('Error sharing video without overlay: $e');
      rethrow;
    }
  }

  Future<void> saveLocalVideoToDownloads(String localPath) async {
    try {
      final dir = await getExtStorageOrDownloadsDirPath();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '$dir/video_$timestamp.mp4';
      final file = await File(localPath).copy(filePath);

      Fluttertoast.showToast(
        msg: "Your video is successfully downloaded",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      MediaScanner.loadMedia(path: file.path);
      OpenFilex.open(file.path);
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to download video. Please try again.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      rethrow;
    }
  }
 Future<String> getExtStorageOrDownloadsDirPath() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    if (Platform.isAndroid) {
      //final extStorageDir = await getExternalStorageDirectory();
      //return extStorageDir?.path ?? documentsDir.path;
      return '/storage/emulated/0/Download';
    } else {
      final downloadsDir = await getDownloadsDirectory();
      return downloadsDir?.path ?? documentsDir.path;
    }
  }
  /// Download video and show success toast when imageUrl starts with "https://video"
  Future<void> downloadVideoWithToast({required String imageUrl}) async {
    try {
      print('Starting video download: $imageUrl');

      final url = Uri.parse(imageUrl);
      final response = await http.get(url);
      final bytes = response.bodyBytes;

      final dir = await getExtStorageOrDownloadsDirPath();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '$dir/video_$timestamp.mp4';
      File file = await File(filePath).create();
      await file.writeAsBytes(bytes);

      print('Successfully downloaded video to: $filePath');
      // Show success toast
      Fluttertoast.showToast(
        msg: "Your video is successfully downloaded",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      MediaScanner.loadMedia(path: file.path);
      // Optionally open the file
      OpenFilex.open(file.path);
    } catch (e) {
      print('Error downloading video: $e');

      // Show error toast
      Fluttertoast.showToast(
        msg: "Failed to download video. Please try again.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );

      rethrow;
    }
  }

  /// Download content based on URL type (image or video) for premium users
  Future<void> downloadPremiumContent({required String imageUrl}) async {
    try {
      // Check if it's a video URL
      if (imageUrl.startsWith('https://video')) {
        await downloadVideoWithToast(imageUrl: imageUrl);
        return;
      }

      // For images, use the existing screenshot method
      await downloadPremiumScreenshot();

      print('Successfully downloaded premium content');
    } catch (e) {
      print('Error downloading premium content: $e');
      rethrow;
    }
  }
}
