import 'dart:io';
import 'dart:developer';
import 'package:bjpnew/global/threeDText.dart';
import 'package:bjpnew/screens/premium-screen-mvvm/phonepe_premiumview.dart';
import 'package:bjpnew/service/video_processer_servvice.dart';
import 'package:bjpnew/utils/utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bjpnew/global/CustomSecondaryButton.dart';
import 'package:bjpnew/global/customloader.dart';
import 'package:bjpnew/global/primary_button.dart';
import 'package:bjpnew/locator/app.locator.dart';
import 'package:bjpnew/screens/edit-profile-mvvm/edit_profile_viewmodel.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/nameplate/first_name_design.dart';
import 'package:bjpnew/screens/nameplate/fourthNameplate.dart';
import 'package:bjpnew/screens/nameplate/secondnameplate.dart';
import 'package:bjpnew/screens/nameplate/thirdnameplate.dart';
import 'package:bjpnew/screens/profile-mvvm/profile_viewmodel.dart';
import 'package:bjpnew/screens/template/edit_poster_button.dart';
import 'package:bjpnew/screens/template/imageViewModel.dart';
import 'package:bjpnew/screens/template/template_left_1.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/services/download_share_image.dart';
import 'package:bjpnew/services/photo_background_removal.dart';
import 'package:bjpnew/services/user_image_operations.dart';
import 'package:bjpnew/global/custom_toast.dart';

import 'package:bjpnew/screens/edit-profile-mvvm/edit_profile_view.dart';
import 'package:path_provider/path_provider.dart';

import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stacked/stacked.dart';
import 'package:transparent_image/transparent_image.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:text_3d/text_3d.dart';

class Template_right_1 extends StatefulWidget {
  final String imageUrl;
  final bool premiumStatus;
  final bool isPoster;
  final bool showCTA;
  final VoidCallback? onImageAdded;
  final bool isHttp;
  final bool isHOme;
  final bool? isBottomsheet;
  final bool? isBirthDay;
  final bool? isBirthdayShare;
  final bool? showLeaderPhotos;
  final String? birthdayPhoto;
  final String? birthdayName;
  final String selectedCategoryId;
  final TemplatesViewModel? viewModel;
//   final VoidCallback? onLeaderImageAdded;
//   final VoidCallback? onnamePlateLoaded;
//  final VoidCallback?  onProfileDetailsChange;

  const Template_right_1({
    Key? key,
    required this.isHttp,
    required this.isHOme,
    required this.imageUrl,
    this.viewModel,
    required this.isPoster,
    required this.premiumStatus,
    required this.showCTA,
    required this.selectedCategoryId,
    // this.onLeaderImageAdded,
    this.onImageAdded,
    this.isBottomsheet,
    this.isBirthDay,
    this.showLeaderPhotos,
    this.birthdayName,
    this.isBirthdayShare,
    this.birthdayPhoto,
    // this.onnamePlateLoaded,
    // this.onProfileDetailsChange
  }) : super(key: key);

  @override
  State<Template_right_1> createState() => _Template_right_1State();
}

class _Template_right_1State extends State<Template_right_1> {
  final ScreenshotController _controller = ScreenshotController();
  final ScreenshotController _Stripcontroller = ScreenshotController();
  final ScreenshotController _userscreenshotController = ScreenshotController();
  // final ImagePicker _picker = ImagePicker();
  final GlobalKey _stripKey = GlobalKey(); // Add GlobalKey for the strip
  bool _isLoading = false;

  // List<File> _uploadedLogos = [];
  TemplatesViewModel viewm = TemplatesViewModel();
  ProfileViewModel profileViewModel = ProfileViewModel();
  EditProfileViewModel editprofileViewModel = EditProfileViewModel();

  Future<List<dynamic>>? _imageListFuture;
  Future<dynamic>? _leaderImageFuture;

  void setLoading(bool isLoading) {
    setState(() {
      _isLoading = isLoading;
    });
  }

  @override
  void didUpdateWidget(covariant Template_right_1 oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.birthdayName != widget.birthdayName) {
      _nameController.text = widget.birthdayName!;
      _displayedName = widget.birthdayName!;
      setState(() {}); // Force UI update
    }

    if (oldWidget.birthdayPhoto != widget.birthdayPhoto) {
      _selectedImagePath = widget.birthdayPhoto;
      setState(() {}); // Force UI update
    }
  }

  @override
  void initState() {
    super.initState();
    // _loadUploadedLogos();

    viewm = widget.viewModel ?? viewm;
    //birthday image and string load..
    if (widget.birthdayName != null && widget.birthdayName!.isNotEmpty) {
      _nameController.text = widget.birthdayName!;
      _displayedName = widget.birthdayName!;
    }
    if (widget.birthdayPhoto != null && widget.birthdayPhoto!.isNotEmpty) {
      _selectedImagePath = widget.birthdayPhoto;
    }

    _getImageData();
    _pickBottomColor();
  }

  var image = [];

  var selectedIndexFornamePlate;

  _getImageData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String str = prefs.getString('CategorySelected') ?? '';
    log("IMage SELCTED STATE CHECKM: " + str);

    var data = await viewm.fetchStateInfos();
    image = data['data'];
    print(image);

    int check = prefs.getInt('count') ?? 0;

    String checkstate = prefs.getString("checkstate") ?? '';
    // selectedIndexFornamePlate = await prefs.getInt("selectedIndex");
    // print('select $selectedIndexFornamePlate');

    if (check == 0 || data['stateName'] != checkstate) {
      await prefs.setString('checkstate', data['stateName']);

      await prefs.setInt('count', 1);

      List<String> stringList =
          image.map((element) => element.toString()).toList();

      await prefs.setStringList('my_string_list', stringList);
    }
  }

  getnameplatedata() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    selectedIndexFornamePlate = await prefs.getInt("selectedIndex");
  }

  void _rebuildUI() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    getnameplatedata();

    return Stack(
      children: [
        ViewModelBuilder<TemplatesViewModel>.reactive(
            viewModelBuilder: () =>
                widget.viewModel ?? locator<TemplatesViewModel>(),
            onModelReady: (model) => model.loadStoredName(),
            onViewModelReady: (viewModel) async {
              _imageListFuture = viewModel.getImageList();
              _leaderImageFuture = viewModel.leaderImage();
              await viewModel.initialize();
            },
            disposeViewModel: false,
            builder: (context, viewModel, child) => RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _imageListFuture = viewModel.getImageList();
                    _leaderImageFuture = viewModel.leaderImage();
                  });
                  await _imageListFuture;
                },
                child: politicalTemplate_id_left1(viewModel, _rebuildUI))),

        // Loading overlay - positioned on top with high z-index
        if (_isLoading)
          Positioned.fill(
            child: CustomLoader(
              message: 'Processing Video..',
              processingStep: _processingStep,
            ),
          ),
      ],
    );
  }

  bool isValidMediaUrl(bool isPoster, String url) {
    if (url.startsWith('https://video')) {
      return true;
    }
    if (isPoster) {
      return url.endsWith('.jpg') ||
          url.endsWith('.jpeg') ||
          url.endsWith('.png') ||
          url.endsWith('.gif') ||
          url.endsWith('.bmp') ||
          url.endsWith('.webp') ||
          url.contains('images') ||
          url.endsWith('.mp4');
    } else {
      return url.endsWith('.mp4') ||
          url.endsWith('.avi') ||
          url.endsWith('.mov') ||
          url.endsWith('.wmv') ||
          url.endsWith('.flv') ||
          url.endsWith('.mkv') ||
          url.contains('video');
    }
  }

  GlobalKey imageKey = GlobalKey();
  Color bottomColor = Colors.grey;

  Future<void> _pickBottomColor() async {
    try {
      // Fetch the image data from the URL

      final http.Response response = await http.get(Uri.parse(widget.imageUrl));
      final Uint8List imageData = response.bodyBytes;

      // Decode the image data to get image dimensions and pixel data
      final img.Image? decodedImage = img.decodeImage(imageData);

      if (decodedImage != null) {
        // Get the bottom-right pixel
        final img.Pixel bottomRightPixel = decodedImage.getPixel(
          decodedImage.width - 1, // x-coordinate (rightmost pixel)
          decodedImage.height - 1, // y-coordinate (bottommost pixel)
        );

        // Convert the Pixel object to a Color
        setState(() {
          bottomColor = Color.fromARGB(
            bottomRightPixel.a.toInt(), // Convert num to int
            bottomRightPixel.r.toInt(), // Convert num to int
            bottomRightPixel.g.toInt(), // Convert num to int
            bottomRightPixel.b.toInt(),
          );
        });
      }
    } catch (e) {
      print("Error picking bottom-right color: $e");
    }
  }

  bool _isShareButtonLoading = false;
  String _processingStep = "";

  void setShareButtonLoading(bool isLoading) {
    setState(() {
      _isShareButtonLoading = isLoading;
    });
  }

  void setProcessingStep(String step) {
    setState(() {
      _processingStep = step;
    });
  }

  void _handleShare(categoryName) async {
    try {
      // For videos, we want to show the full-screen loading indicator
      // For images, we just want to show the button loading indicator
      bool isVideo = widget.imageUrl.startsWith('https://video');

      // Determine media type and track Mixpanel event
      String mediaType = isVideo ? 'video' : 'image';
      String mediaUrl = widget.imageUrl;

      // Show button loading indicator for all content types
      setShareButtonLoading(true);

      // For videos, show the full-screen loading indicator
      if (isVideo) {
        // Show the full-screen loading indicator
        setLoading(true);
        setProcessingStep("Downloading video...");
      }

      await viewm.conditionalButtonClick1(
        controller: !isVideo ? _controller : _Stripcontroller,
        context: context,
        imageUrl: widget.imageUrl,
        isTestUser: false,
        premiumStatus: widget.premiumStatus,
        isPoster: !isVideo,
        setLoading: setLoading,
        userController: _userscreenshotController,
        isBirthday: widget.isBirthDay,
        birthdayPhoto: _selectedImagePath,
        birthdayName: _nameController.text,
        // coordinates: widget.coordinates,
        // postType: widget.postType,
        // backgroundUrl: widget.backgroundUrl,
        onProcessingStep: (step) {
          // Update the processing step message
          setProcessingStep(step);

          // Make sure the loading indicator is visible during all steps for videos
          if (!_isLoading && isVideo) {
            setLoading(true);
          }
        },
      );

      // Hide loading indicators after processing is complete
      if (isVideo) {
        // For videos, add a small delay so the user can see the completion message
        await Future.delayed(Duration(milliseconds: 800));
        setLoading(false);
      }

      setShareButtonLoading(false);
    } catch (e) {
      // Make sure loading indicators are hidden in case of error
      setLoading(false);
      setShareButtonLoading(false);
      //debugPrint("Error sharing: $e");

      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Failed to process video. Please try again.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  bool isVideoFile(String imageUrl) {
    return imageUrl.endsWith('.mp4') ||
        imageUrl.endsWith('.mov') ||
        imageUrl.endsWith('.avi') ||
        imageUrl.contains('https://videos');
  }

  var matchedData = [];
  Widget politicalTemplate_id_left1(
      TemplatesViewModel viewModel, VoidCallback onloaded) {
    log("URL : " + widget.imageUrl);
    List<dynamic> imageData = viewModel.imageData;
    String? firstImage = imageData.isNotEmpty ? imageData.first : null;
    List<dynamic>? remainingImages =
        imageData.length > 1 ? imageData.sublist(1) : null;
    return !isValidMediaUrl(widget.isPoster, widget.imageUrl)
        ? Container()
        : Container(
            decoration: BoxDecoration(color: Colors.white),
            child: Column(
              children: [
                Container(
                  //  height: isVideoFile(  widget.imageUrl) ? MediaQuery.of(context).size.height *0.:  MediaQuery.of(context).size.height ,
                  padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.height * 0.01),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    color: Colors.grey,
                  ),
                  child: Column(
                    children: [
                      Screenshot(
                        controller: _controller,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black),
                            color: Colors.white,
                          ),
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Column(
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        clipBehavior: Clip.hardEdge,
                                        child: widget.isPoster
                                            ? isVideoFile(widget.imageUrl)
                                                ? TemplateVideo(
                                                    videoUrl: widget.imageUrl,
                                                    premiumStatus: true,
                                                    showCTA: false,
                                                  )
                                                : widget.isHttp
                                                    ? FadeInImage.memoryNetwork(
                                                        image: widget.imageUrl,
                                                        placeholder:
                                                            kTransparentImage,
                                                      )
                                                    : widget.imageUrl
                                                            .startsWith(
                                                                'Asset/')
                                                        ? Image.asset(
                                                            widget.imageUrl,
                                                            fit: BoxFit.cover,
                                                          )
                                                        : TemplateVideo(
                                                            videoUrl:
                                                                widget.imageUrl,
                                                            premiumStatus:
                                                                false,
                                                            showCTA: false,
                                                          )
                                            : ClipRRect(
                                                clipBehavior: Clip.hardEdge,
                                                child:
                                                    FadeInImage.memoryNetwork(
                                                  image: widget.imageUrl,
                                                  placeholder:
                                                      kTransparentImage,
                                                ),
                                              ),
                                      ),

                                      // child: widget.isPoster
                                      //     ? FadeInImage.memoryNetwork(
                                      //         image: widget.imageUrl,
                                      //         placeholder: kTransparentImage)
                                      //     : TemplateVideo(
                                      //         videoUrl: widget.imageUrl,
                                      //         premiumStatus: false,
                                      //         showCTA: false)),
                                      if (widget.isBirthDay == null &&
                                              widget.showLeaderPhotos != null &&
                                              widget.showLeaderPhotos! ||
                                          widget.isBirthDay == false ||
                                          viewModel.showLeaderPhotos)
                                        isVideoFile(widget.imageUrl)
                                            ? SizedBox()
                                            : Row(
                                                children: [
                                                  Container(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 5),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Display first image separately
                                                          if (firstImage !=
                                                              null)
                                                            SizedBox(
                                                              height: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .height *
                                                                  0.08,
                                                              child: Container(
                                                                width: MediaQuery.of(
                                                                            context)
                                                                        .size
                                                                        .width *
                                                                    0.133,
                                                                margin: EdgeInsets
                                                                    .only(
                                                                        left: 3,
                                                                        right:
                                                                            3),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  border: Border.all(
                                                                      color: Colors
                                                                          .green),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              5.0),
                                                                  image:
                                                                      DecorationImage(
                                                                    image: firstImage.startsWith(
                                                                            'http')
                                                                        ? NetworkImage(
                                                                            firstImage)
                                                                        : FileImage(File(firstImage))
                                                                            as ImageProvider,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          SizedBox(
                                                            width: 1,
                                                          ),
                                                          (remainingImages !=
                                                                      null &&
                                                                  remainingImages
                                                                      .isNotEmpty)
                                                              ? Container(
                                                                  height: getHeight(
                                                                      context,
                                                                      remainingImages),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  width: MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .width *
                                                                      0.6,
                                                                  child: Wrap(
                                                                    spacing:
                                                                        5.0, // Horizontal spacing between images
                                                                    runSpacing:
                                                                        5.0, // Vertical spacing between rows
                                                                    alignment:
                                                                        WrapAlignment
                                                                            .start,
                                                                    children: List.generate(
                                                                        remainingImages
                                                                            .length,
                                                                        (index) {
                                                                      return Container(
                                                                        width: getWidth(
                                                                            context,
                                                                            remainingImages), // Adjust width accordingly
                                                                        height: MediaQuery.of(context).size.height *
                                                                            0.06, // Adjust height
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          border:
                                                                              Border.all(color: Colors.green),
                                                                          borderRadius:
                                                                              BorderRadius.circular(5.0),
                                                                          image:
                                                                              DecorationImage(
                                                                            image: remainingImages[index].startsWith('http')
                                                                                ? NetworkImage(remainingImages[index])
                                                                                : FileImage(File(remainingImages[index])) as ImageProvider,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    }),
                                                                  ),
                                                                )
                                                              : SizedBox(
                                                                  width: firstImage !=
                                                                          null
                                                                      ? MediaQuery.of(context)
                                                                              .size
                                                                              .width *
                                                                          0.6
                                                                      : 0.0),
                                                        ],
                                                      ),
                                                      // child: FutureBuilder<
                                                      //     List<dynamic>>(
                                                      //   future:
                                                      //       _imageListFuture,
                                                      //   builder: (context,
                                                      //       snapshot) {
                                                      //     if (snapshot
                                                      //             .connectionState ==
                                                      //         ConnectionState
                                                      //             .waiting) {
                                                      //       return SizedBox();
                                                      //       // return Center(
                                                      //       //     child:
                                                      //       //         CircularProgressIndicator());
                                                      //     } else if (snapshot
                                                      //         .hasError) {
                                                      //       return Center(
                                                      //           child: Text(
                                                      //               'Error: ${snapshot.error}'));
                                                      //     } else if (!snapshot
                                                      //             .hasData ||
                                                      //         snapshot.data!
                                                      //             .isEmpty) {
                                                      //       return Center(
                                                      //           child:
                                                      //               Text(''));
                                                      //     } else {
                                                      //       List<dynamic>
                                                      //           imageData =
                                                      //           viewModel
                                                      //               .imageData;
                                                      //       matchedData =
                                                      //           imageData;

                                                      //       // Separate first image
                                                      //       var firstImage =
                                                      //           imageData.first;
                                                      //       var remainingImages =
                                                      //           imageData
                                                      //               .sublist(1);
                                                      //       // print("full $imageData");
                                                      //       // print("half $firstImage");
                                                      //       // print("other $remainingImages");

                                                      //       return Row(
                                                      //         crossAxisAlignment:
                                                      //             CrossAxisAlignment
                                                      //                 .start,
                                                      //         mainAxisAlignment:
                                                      //             MainAxisAlignment
                                                      //                 .start,
                                                      //         children: [
                                                      //           // Display first image separately
                                                      //           SizedBox(
                                                      //             height: MediaQuery.of(
                                                      //                         context)
                                                      //                     .size
                                                      //                     .height *
                                                      //                 0.08,
                                                      //             child:
                                                      //                 Container(
                                                      //               width: MediaQuery.of(context)
                                                      //                       .size
                                                      //                       .width *
                                                      //                   0.133,
                                                      //               margin: EdgeInsets.only(
                                                      //                   left: 3,
                                                      //                   right:
                                                      //                       3),
                                                      //               decoration:
                                                      //                   BoxDecoration(
                                                      //                 border: Border.all(
                                                      //                     color:
                                                      //                         Colors.green),
                                                      //                 borderRadius:
                                                      //                     BorderRadius.circular(
                                                      //                         5.0),
                                                      //                 image:
                                                      //                     DecorationImage(
                                                      //                   image: firstImage.startsWith('http')
                                                      //                       ? NetworkImage(
                                                      //                           firstImage)
                                                      //                       : FileImage(File(firstImage))
                                                      //                           as ImageProvider,
                                                      //                   fit: BoxFit
                                                      //                       .cover,
                                                      //                 ),
                                                      //               ),
                                                      //             ),
                                                      //           ),
                                                      //           SizedBox(
                                                      //             width: 1,
                                                      //           ),
                                                      //           Container(
                                                      //             height: getHeight(
                                                      //                 context,
                                                      //                 remainingImages),
                                                      //             padding:
                                                      //                 EdgeInsets
                                                      //                     .zero,
                                                      //             width: MediaQuery.of(
                                                      //                         context)
                                                      //                     .size
                                                      //                     .width *
                                                      //                 0.6,
                                                      //             child: Wrap(
                                                      //               spacing:
                                                      //                   5.0, // Horizontal spacing between images
                                                      //               runSpacing:
                                                      //                   5.0, // Vertical spacing between rows
                                                      //               alignment:
                                                      //                   WrapAlignment
                                                      //                       .start,
                                                      //               children: List.generate(
                                                      //                   remainingImages
                                                      //                       .length,
                                                      //                   (index) {
                                                      //                 return Container(
                                                      //                   width: getWidth(
                                                      //                       context,
                                                      //                       remainingImages), // Adjust width accordingly
                                                      //                   height: MediaQuery.of(context).size.height *
                                                      //                       0.06, // Adjust height
                                                      //                   decoration:
                                                      //                       BoxDecoration(
                                                      //                     border:
                                                      //                         Border.all(color: Colors.green),
                                                      //                     borderRadius:
                                                      //                         BorderRadius.circular(5.0),
                                                      //                     image:
                                                      //                         DecorationImage(
                                                      //                       image: remainingImages[index].startsWith('http')
                                                      //                           ? NetworkImage(remainingImages[index])
                                                      //                           : FileImage(File(remainingImages[index])) as ImageProvider,
                                                      //                       fit:
                                                      //                           BoxFit.cover,
                                                      //                     ),
                                                      //                   ),
                                                      //                 );
                                                      //               }),
                                                      //             ),
                                                      //           ),
                                                      //         ],
                                                      //       );
                                                      //     }
                                                      //   },
                                                      // ),
                                                    ),
                                                  ),
                                                  CircleAvatar(
                                                      radius:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .height *
                                                              0.046,
                                                      backgroundColor:
                                                          Colors.white,
                                                      backgroundImage:
                                                          AssetImage(viewModel
                                                                  .isBjp
                                                              ? "Asset/Political Logos/BJP-Logo1.png"
                                                              : "Asset/Political Logos/Congress-Logo.png")),
                                                ],
                                              ),
                                      //new birthday section..
                                      if (widget.isBirthDay != null &&
                                          widget.isBirthDay!)
                                        ..._buildBirthdayWidgets(),
                                    ],
                                  ),
                                  viewModel.getSelectedWidget(
                                      _Stripcontroller, _stripKey, bottomColor)
                                ],
                              ),
                              Positioned(
                                  right: (MediaQuery.of(context).size.width) *
                                      -.015,
                                  bottom:
                                      viewModel.getHeightForNamePlate(context),
                                  child: Screenshot(
                                    controller: _userscreenshotController,
                                    child: GestureDetector(
                                      onTap: () async {
                                        showCustomDialog(context, viewModel);
                                        // var changedImage = await viewModel
                                        //     .userImageChange(context);
                                        // if (changedImage != null) {
                                        //   await removeBackground(
                                        //       changedImage, false);
                                        //   widget.onImageAdded?.call();
                                        // }
                                      },
                                      child: FutureBuilder(
                                          future: viewModel.leaderImage(),
                                          builder: (context, snapshot) {
                                            //  print(snapshot.data);

                                            return Container(
                                                //  color: Colors.red,
                                                //  padding:EdgeInsets.only(left: MediaQuery.of(context).size.width*0.076),
                                                alignment:
                                                    Alignment.bottomRight,
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.2 *
                                                    viewModel.imageSizeFactor,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.37 *
                                                    viewModel.imageSizeFactor,
                                                // height:
                                                //     selectedIndexFornamePlate ==
                                                //             2
                                                //         ? MediaQuery.of(context)
                                                //                 .size
                                                //                 .height *
                                                //             .26
                                                //         : MediaQuery.of(context)
                                                //                 .size
                                                //                 .height *
                                                //             .2,
                                                // width:
                                                //     selectedIndexFornamePlate ==
                                                //             2
                                                //         ? MediaQuery.of(context)
                                                //                 .size
                                                //                 .width *
                                                //             0.34
                                                //         : MediaQuery.of(context)
                                                //                 .size
                                                //                 .width *

                                                //              0.37,
                                                child: snapshot.data
                                                // != null ? ClipRect(
                                                //   child: Image(
                                                //     image:(snapshot.data as Image).image,
                                                //     fit: BoxFit.cover, // Ensures the image covers both height and width
                                                //     width: double.infinity,
                                                //     height: double.infinity,
                                                //   ),
                                                // ) : snapshot.data
                                                );
                                          }),
                                    ),
                                  ))
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                widget.showCTA ? returnCTA(viewModel, _rebuildUI) : SizedBox(),
              ],
            ),
          );
  }

  String _displayedName = "Click to add a name"; // Default text
  TextEditingController _nameController = TextEditingController();

  void _editName(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enter Name'),
        content: TextField(
          controller: _nameController,
          decoration: InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _displayedName = _nameController.text.isEmpty
                    ? "No name provided"
                    : _nameController.text;
              });
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text('Done'),
          ),
        ],
      ),
    );
  }

  String? _selectedImagePath;
  Future<void> _pickImage() async {
    // final XFile? pickedImage =
    //     await _imagePicker.pickImage(source: ImageSource.gallery);

    ThemeData themeData = Theme.of(context);
    final XFile? pickedImage =
        await UserImage().pickImage(themeData, isSquare: true);

    if (pickedImage != null) {
      setState(() {
        _selectedImagePath = pickedImage.path;
      });
    }
  }

  List<Widget> _buildBirthdayWidgets() {
    bool isBirthdayPremiumScreen = widget.isBirthdayShare != null &&
        widget.isBirthdayShare! &&
        widget.isBirthDay != null &&
        widget.isBirthDay!;
    double topMarginOne = isBirthdayPremiumScreen
        ? MediaQuery.of(context).size.height * 0.07
        : MediaQuery.of(context).size.height * 0.095;
    double topMarginTwo = isBirthdayPremiumScreen
        ? topMarginOne + MediaQuery.of(context).size.width * 0.54
        // : MediaQuery.of(context).size.height * 0.355;
        : topMarginOne + MediaQuery.of(context).size.width * 0.61;
    return [
      Positioned(
        right: 0,
        left: 0,
        top: topMarginOne,
        child: GestureDetector(
          onTap: _pickImage,
          child: LayoutBuilder(builder: (context, constraints) {
            double containerSize = isBirthdayPremiumScreen
                ? constraints.maxWidth * 0.6
                : MediaQuery.of(context).size.width * 0.54;
            return Container(
              width: containerSize,
              height: containerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.grey),
                image: DecorationImage(
                  // image: _selectedImagePath == null
                  //     ? AssetImage('Asset/SVG/ImagePlaceholder.svg')
                  //         as ImageProvider
                  //     : FileImage(File(_selectedImagePath!)),
                  image: Utils().loadImageP(_selectedImagePath),
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                ),
              ),
              child: _selectedImagePath != null
                  ? SizedBox()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 40),
                        SizedBox(height: 6),
                        Text(
                          "Add Birthday Photo",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
            );
          }),
        ),
      ),
      Positioned(
        top: topMarginTwo,
        left: 0,
        right: 0, // Make sure it stretches within the Stack
        child: GestureDetector(
          onTap: () => _editName(context),
          child: Align(
            alignment: Alignment.center, // Center it properly
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: ThreeDTextWidget(
                text: _displayedName,
                fontSize: 30.0,
                textColor: Colors.yellow,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Future<void> shareAssetImage() async {
    // Step 1: Load the asset image into memory
    final byteData = await rootBundle.load('Asset/Images/share.jpeg');

    // Step 2: Write the image to a temporary file
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/share_image.jpeg');
    await file.writeAsBytes(byteData.buffer.asUint8List());

    // Step 3: Get the share link from SharedPreferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var textlist = prefs.getString('shareLink');

    // Step 4: Share the file
    await Share.shareXFiles(
      [XFile(file.path)], // Share the image file
      text:
          'अपने फोटो के साथ अपनी पार्टी का दैनिक पोस्टर पायें अभी ऐप डाउनलोड करें: $textlist', // Add the text
    );
  }

  void showCustomDialog(BuildContext context, TemplatesViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          titlePadding: EdgeInsets.fromLTRB(12, 12, 12, 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          title: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.center,
                child: Text(
                  'Choose One Option',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: Icon(Icons.close, color: Colors.grey),
                  onPressed: () {
                    Navigator.pop(context); // Close dialog when tapped
                  },
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  var changedImage = await viewModel.userImageChange(context);
                  if (changedImage != null) {
                    await removeBackground(changedImage, false);
                    widget.onImageAdded?.call();
                  }
                  print("Change User Photo Pressed");
                },
                child: Text('Change User Photo'),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  // Close the current dialog or screen
                  Navigator.pop(context);

                  // Use Future.delayed to wait for the pop to complete before showing the bottom sheet

                  _showImageSizeBottomSheet(context, viewModel);
                },
                child: Text('Change User Pic Size'),
              ),
            ],
          ),
        );
      },
    );
  }

  void showfontsize(BuildContext context, TemplatesViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          title: Center(child: Text('Choose One Option')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  DialogHelper.showTextSizeDialog(context, viewModel, 'text1');
                },
                child: Text('Change Name Font Size'),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  DialogHelper.showTextSizeDialog(context, viewModel, 'text2');
                },
                child: Text('change Position Font Size'),
              ),
            ],
          ),
        );
      },
    );
  }

  double getHeight(BuildContext context, List<dynamic> remainingImages) {
    int rows = (remainingImages.length / 4)
        .ceil(); // Ensures images wrap after 4 items

    if (remainingImages.length > 7) {
      return MediaQuery.of(context).size.height * (0.05 / rows);
    } else if (remainingImages.length > 4) {
      return MediaQuery.of(context).size.height * (0.06 / rows);
    } else {
      return MediaQuery.of(context).size.height * 0.075;
    }
  }

  double getWidth(BuildContext context, List<dynamic> remainingImages) {
    if (remainingImages.length > 7) {
      return MediaQuery.of(context).size.width * 0.07;
    } else if (remainingImages.length > 4) {
      return MediaQuery.of(context).size.width * 0.08;
    } else {
      return MediaQuery.of(context).size.width * 0.125;
    }
  }

  Widget returnUploadPhoto(
      TemplatesViewModel viewModel, VoidCallback onloaded) {
    return CustomSecondaryButton(
      showIcon: false,
      leadingIcon: 'Asset/Icons/Download-Icon.svg',
      bgcolor: Colors.grey,
      onPressed: () async {
        _showUpEditPoster(context, viewModel, onloaded);
      },
      buttonText: "Edit Poster - Profile, Design, Leader photo",
      buttonColor: Colors.black,
    );
  }

  Future<void> _showUpEditPoster(BuildContext context,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.5,
                        onTap: () async {
                          _showUploadLogoDialog(
                              context, image, viewModel, onloaded);
                          Navigator.pop(context);
                        },
                        text: 'Add More Leader Photo'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.4,
                        onTap: () async {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => EditProfileView(
                                      isHome: widget.isHOme,
                                      onDetailsSaved: () {
                                        setState(() {});
                                      },
                                    )),
                          );
                        },
                        text: 'Edit Profile'),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.5,
                        onTap: () {
                          _showNamePlateDesigns(context, viewModel, onloaded);

                          Navigator.pop(context);
                        },
                        text: 'Change Name Plate'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(context);
                          await profileImageGrid(context, profileViewModel);
                          widget.onImageAdded!.call();
                        },
                        text: 'Change Your Photo')
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.4,
                        onTap: () async {
                          _showFontTypeDesigns(context, viewModel, onloaded);
                          Navigator.pop(context);
                        },
                        text: 'Change Font Type'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(context).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(context);
                          _showImageSizeBottomSheet(context, viewModel);
                          widget.onImageAdded!.call();
                        },
                        text: 'Change Image size')
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                EditButtons(
                    width: MediaQuery.of(context).size.width * 0.4,
                    onTap: () async {
                      Navigator.pop(context);
                      showfontsize(context, viewModel);

                      widget.onImageAdded!.call();
                    },
                    text: 'Change Font size')
              ],
            ),
          );
        });
  }

  Future<void> _showFontTypeDesigns(BuildContext context,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> fontFamilies = [
      'AnekTelugu',
      'Anek',
      'Baloo2',
      'Mukta',
      'Arya',
      'Work-Sans'
    ];

    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            padding: EdgeInsets.all(16.0),
            height: 200,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ElevatedButton(onPressed: (){
                  //    viewModel.updateFontFamily(font);
                  //    onloaded.call() ;
                  //   Navigator.pop(context);
                  // }, child: Text("Save")),
                  DropdownButton<String>(
                    value: viewModel.selectedFontFamily,
                    items: fontFamilies.map((font) {
                      return DropdownMenuItem<String>(
                        value: font,
                        child: Text(
                          font, // Display font name in its own style
                          style: TextStyle(fontFamily: font, fontSize: 20),
                        ),
                      );
                    }).toList(),
                    onChanged: (newFont) {
                      if (newFont != null) {
                        viewModel.updateFontFamily(newFont);
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        });
  }

  Future<void> profileImageGrid(
      BuildContext context, ProfileViewModel profileViewModel) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                //  padding: const EdgeInsets.symmetric(  vertical: 16 , ),
                // alignment: Alignment.topLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Saved Profile Pictures',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Work-Sans',
                        fontWeight: FontWeight.w500,
                        color: Colors.orange,
                      ),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () async {
                        await profileViewModel.userImageChange(context);
                        widget.onImageAdded!.call();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        // onPrimary: Colors.white,
                      ),
                      child: Text(
                        "Change Photo",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: FutureBuilder(
                  future: UserImage().returnListFileAddress(),
                  builder: (BuildContext context, AsyncSnapshot snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      List<File> returnedUserAddress = snapshot.data;
                      returnedUserAddress =
                          returnedUserAddress.reversed.toList();
                      return Container(
                        height: (MediaQuery.of(context).size.height * 0.25) *
                            snapshot.data.length,
                        child: GridView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          scrollDirection: Axis.vertical,
                          shrinkWrap: true,
                          itemCount: snapshot.data.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (BuildContext GridContext, int index) {
                            return GestureDetector(
                              onTap: () {
                                profileViewModel.prefs
                                    .setInt('SelectedID', index);
                                widget.onImageAdded!.call();
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                  content: Text('Photo Updated'),
                                  duration: Duration(seconds: 1),
                                ));
                                // showCustomModalBottomSheet(
                                //   index,
                                //   context,
                                //   // profileviewModel,
                                // );
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    height:
                                        (MediaQuery.of(context).size.height *
                                            0.25),
                                    width: (MediaQuery.of(context).size.height *
                                        0.25),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color:
                                            profileViewModel.selectedID == index
                                                ? Colors.green
                                                : Colors.grey,
                                        width: 3,
                                        strokeAlign:
                                            BorderSide.strokeAlignOutside,
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    clipBehavior: Clip.hardEdge,
                                    child: Image.file(
                                      returnedUserAddress[index],
                                      fit: BoxFit.contain,
                                      height:
                                          (MediaQuery.of(context).size.height *
                                              0.17),
                                      width:
                                          (MediaQuery.of(context).size.width *
                                              0.17),
                                      alignment: Alignment.topCenter,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                        color:
                                            profileViewModel.selectedID == index
                                                ? Colors.green
                                                : Colors.grey,
                                        shape: BoxShape.circle),
                                    child: Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    } else {
                      return SizedBox();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int findImagePosition(var imageUrl) {
    print(imageUrl);

    print(matchedData.indexOf(imageUrl) + 1);
    return matchedData.indexOf(imageUrl) + 1; // +1 to make it 1-based index
  }

  String normalizeData(String data) {
    // Remove "File: " prefix if present
    if (data.startsWith('File: ')) {
      data = data.replaceFirst('File: ', '');
    }

    data = data.replaceAll("'", "");

    // Trim leading/trailing spaces
    data = data.trim();

    // Print for debugging purposes

    return data;
  }

  Future<void> _showUploadLogoDialog(BuildContext context, var data,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var imageDatas = viewModel.imageData;

    print(matchedData);
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return Container(
            padding: EdgeInsets.all(16.0),
            height: 350,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Add Leader Photo',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                          Text(
                            '(Limit 10 Leaders)',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.height * 0.02,
                      ),
                      Container(
                        // height: MediaQuery.of(context).size.height * 0.13,
                        width: MediaQuery.of(context).size.width * 0.13,
                        //  margin: EdgeInsets.all(  5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey, width: 3.0),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () async {
                            // if(matchedData.length !< 10){
                            await viewModel.addMultiLogos();
                            //                            showToast(context, "Photo has been added !");
                            //                           }else{
                            //  showToast(context, "LeaderLogo Limit 10 Completed!");
                            //                           }

                            Navigator.pop(context);
                          },
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.height * 0.02,
                      ),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor:
                                  Color.fromARGB(255, 231, 231, 231),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              )),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text("Done",
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.black87,
                                  fontFamily: 'Mukta')),
                        ),
                      )
                    ],
                  ),
                  // Checkbox for showing leader photos
                  widget.isBirthDay == true
                      ? CheckboxListTile(
                          title: Text("Show Leader Photos"),
                          value: viewModel
                              .showLeaderPhotos, // Bind the checkbox value to the state variable
                          onChanged: (bool? value) {
                            viewModel.setShowLeaderPhotos(
                                value ?? false); // Update the state variable
                            widget.onImageAdded?.call();
                            Navigator.pop(context);
                          },
                        )
                      : SizedBox(),
                  SizedBox(height: 16.0),
                  data == null
                      ? SizedBox()
                      : SizedBox(
                          height: MediaQuery.of(context).size.height * 0.29,
                          child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 3,
                                mainAxisSpacing: 2,
                              ),
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: data.length,
                              itemBuilder: (BuildContext context, int index) {
                                print(data);
                                var matchedPosition =
                                    findImagePosition(data[index]);
                                //                             if (index == 0) {
                                //                               return Column(
                                //                                 children: [

                                //                 SizedBox(height: 1,)
                                //   ],
                                // );
                                //                             } else {
                                File imagePath = File(data[index]);
                                // bool  isSelected =   viewModel.isSelectedlocator(imagePath);
                                // bool isSelected = imageDatas!.contains(data[index]);
                                return Column(
                                  children: [
                                    FutureBuilder<bool>(
                                        future: viewModel.isSelectedlocator(
                                            imagePath), // Update to use Future<bool>
                                        builder: (context, snapshot) {
                                          bool isSelected =
                                              snapshot.data ?? false;

                                          return GestureDetector(
                                              onTap: () async {
                                                if (isSelected) {
                                                  viewModel
                                                      .removeImage(data[index]);
                                                  widget.onImageAdded?.call();
                                                  onloaded();
                                                  showToast(context,
                                                      "Photo has been removed !");
                                                  // Navigator.pop(context);
                                                  setState(() {});
                                                } else {
                                                  viewModel
                                                      .addImage(data[index]);
                                                  widget.onImageAdded?.call();
                                                  onloaded();
                                                  showToast(context,
                                                      "Photo has been added !");
                                                  // Navigator.pop(context);
                                                  setState(() {});
                                                }
                                                widget.onImageAdded?.call();
                                                viewModel.notifyListeners();
                                              },
                                              child: Container(
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.11,
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.11,
                                                  margin:
                                                      EdgeInsets.only(right: 5),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    image: DecorationImage(
                                                      image:
                                                          FileImage(imagePath),
                                                      //  NetworkImage(imagePath),
                                                      fit: BoxFit.cover,
                                                    ),
                                                    border: isSelected
                                                        ? Border.all(
                                                            color: Colors.green,
                                                            width: 3.0)
                                                        : null,
                                                  ),
                                                  child: Stack(
                                                    children: [
                                                      isSelected
                                                          ? Container(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(2),
                                                              decoration: BoxDecoration(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  color: Colors
                                                                      .green),
                                                              child: Icon(
                                                                Icons.check,
                                                                color: Colors
                                                                    .white,
                                                                size: 20,
                                                              ))
                                                          : SizedBox(),
                                                    ],
                                                  )));
                                        }),
                                    // matchedPosition == 0
                                    //     ? SizedBox()
                                    //     : Text("Position : ${matchedPosition}")
                                  ],
                                );
                              }
                              // },
                              ),
                        ),
                  SizedBox(
                    height: 5,
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.29,
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 3,
                        mainAxisSpacing: 2,
                      ),
                      itemCount: viewModel.uploadedLogos.length,
                      itemBuilder: (BuildContext context, int index) {
                        File imagePath = viewModel.uploadedLogos[index];
                        //  bool isSelected = viewModel.isSelectedlocator(imagePath);
                        // bool isSelected = imageDatas!.contains(imagePath.path);
                        String normalizedData1 =
                            normalizeData(imagePath.toString());
                        //  print(matchedData);
                        //  print(matchedData[4]);
                        //  print(normalizedData1);
                        //  print(matchedData[4]==normalizedData1);
                        var matchedPosition =
                            findImagePosition(normalizedData1);

                        return Column(
                          children: [
                            FutureBuilder<bool>(
                                future: viewModel.isSelectedlocator(
                                    imagePath), // Update to use Future<bool>
                                builder: (context, snapshot) {
                                  bool isSelected = snapshot.data ?? false;

                                  return GestureDetector(
                                    onTap: () async {
                                      if (isSelected) {
                                        viewModel.removeImage(imagePath);
                                        widget.onImageAdded?.call();
                                        onloaded();
                                        showToast(context,
                                            "Photo has been removed !");
                                        // Navigator.pop(context);
                                        setState(() {});
                                      } else {
                                        viewModel.addImage(imagePath);
                                        widget.onImageAdded?.call();
                                        onloaded();
                                        showToast(
                                            context, "Photo has been added !");
                                        // Navigator.pop(context);
                                        setState(() {});
                                      }

                                      widget.onImageAdded?.call();
                                    },
                                    child: Container(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.11,
                                      width:
                                          MediaQuery.of(context).size.height *
                                              0.11,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        image: DecorationImage(
                                          image: FileImage(
                                              viewModel.uploadedLogos[index]),
                                          fit: BoxFit.cover,
                                        ),
                                        border: isSelected
                                            ? Border.all(
                                                color: Colors.green, width: 3.0)
                                            : Border.all(
                                                color: Colors.blueGrey,
                                                width: 2.0),
                                      ),
                                      child: Stack(
                                        children: [
                                          isSelected
                                              ? Container(
                                                  padding: EdgeInsets.all(2),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Colors.green),
                                                  child: Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ))
                                              : SizedBox()
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                            matchedPosition == 0
                                ? SizedBox()
                                : Text("Position : ${matchedPosition}")
                          ],
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> _showNamePlateDesigns(BuildContext context,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 10,
              ),
              Text(
                "Select Another Name Plate Design",
                style: TextStyle(fontSize: 20),
              ),
              Container(
                padding: EdgeInsets.all(16.0),
                height: 1000,
                child: ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: viewModel.images.length,
                  itemBuilder: (context, index) {
                    bool isSelected = viewModel.selectedIndex == index;

                    return GestureDetector(
                      onTap: () {
                        viewModel.selectIndex(index);
                        // _updateNamePlateData();
                        widget.onImageAdded!.call();
                        Navigator.pop(context);
                      },
                      child: Container(
                        margin: EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? Colors.green : Colors.grey,
                            width: 2.0,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text("NamePlate Design ${index + 1}"),
                            Stack(
                              children: [
                                Image.asset(viewModel.images[index]),
                                isSelected
                                    ? Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        ),
                                      )
                                    : Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Icon(
                                          Icons.check_circle,
                                          color: Colors.grey,
                                        ),
                                      ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageSizeBottomSheet(
      BuildContext context, TemplatesViewModel viewModel) {
    // Get initial slider value
    double initialSliderValue = (viewModel.imageSizeFactor - 1.0) * 100;
    print(initialSliderValue);
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Container(
                padding: EdgeInsets.all(16),
                height: 200,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Adjust Image Size', style: TextStyle(fontSize: 18)),
                    SizedBox(height: 10),

                    // Slider for both width and height adjustment
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('-30%', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Slider(
                            value: initialSliderValue.clamp(-30.0, 30.0),
                            min: -30,
                            max: 29.9,
                            divisions: 12, // 10% increments
                            label: '${initialSliderValue.round()}%',
                            onChanged: (newValue) {
                              setState(() {
                                initialSliderValue = newValue;
                              });
                            },
                            onChangeEnd: (newValue) {
                              viewModel
                                  .changeImageSize(newValue.clamp(-30.0, 30.0));
                            },
                          ),
                        ),
                        Text('+30%', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        });
  }

  Widget returnCTA(TemplatesViewModel viewModel, VoidCallback onloaded) {
    bool showMoreFlag =
        (widget.isBirthdayShare != null && widget.isBirthdayShare!);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool isWideScreen = constraints.maxWidth > 600;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    flex: 3,
                    child: PrimaryButton(
                      iconPath: 'Asset/Icons/Whatsapp-Icon.svg',
                      isEnabled: true,
                      isLoading: _isShareButtonLoading,
                      onTap: () async {
                        // await viewModel.conditionalButtonClick1(
                        //   controller:
                        //       !widget.imageUrl.startsWith('https://video')
                        //           ? _controller
                        //           : _Stripcontroller,
                        //   context: context,
                        //   imageUrl: widget.imageUrl,
                        //   isTestUser: false,
                        //   premiumStatus: widget.premiumStatus,
                        //   isPoster:
                        //       !widget.imageUrl.startsWith('https://video'),
                        //   setLoading: setLoading,
                        //   userController: _userscreenshotController,
                        //   isBirthday: widget.isBirthDay,
                        //   birthdayPhoto: _selectedImagePath,
                        //   birthdayName: _nameController.text,
                        // );

                        String categoryName = await viewModel
                            .getCategoryNameById(widget.selectedCategoryId);
                        //debugPrint(widget.isBirthDay.toString()) ;

                        if (widget.isBirthDay != null) {
                          if (_selectedImagePath == null ||
                              _nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Add Birthday Photo and Enter name')),
                            );
                            return;
                          } else {
                            _handleShare(categoryName);
                          }
                        }

                        _handleShare(categoryName);
                      },
                      height: 48,
                      color: Colors.green,
                      label: "| Share With Your Photo",
                    ),
                  ),
                  if (isWideScreen) SizedBox(width: 2),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      child: IconButton(
                          onPressed: () async {
                            showContactUsDialog(context, viewModel);
                          },
                          icon: Icon(
                            Icons.download,
                            color: Colors.white,
                            size: 25,
                          ),
                          // label: Text(""),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ))),
                    ),
                  ),
                ],
              ),
              showMoreFlag ? SizedBox() : const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  showMoreFlag
                      ? SizedBox()
                      : Expanded(child: returnUploadPhoto(viewModel, onloaded))
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void showContactUsDialog(BuildContext context, TemplatesViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Poster Share or Download',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 30),
              ElevatedButton.icon(
                icon: Icon(Icons.share),
                label: Text('Share Without Photo'),
                onPressed: () async {
                  // if (widget.premiumStatus) {
                  //   await DownloadShareImage(controller: _controller)
                  //       .downloadPremiumScreenshot();
                  // } else {
                  //   await DownloadShareImage()
                  //       .nonPremiumShare(imageUrl: widget.imageUrl);
                  // }

                  if (widget.premiumStatus) {
                    // Check if it's a video URL and handle accordingly
                    if (widget.imageUrl.startsWith('https://video')) {
                      bool isVideo =
                          widget.imageUrl.startsWith('https://video');

                      // // Determine media type and track Mixpanel event
                      // String mediaType = isVideo ? 'video' : 'image';
                      // String mediaUrl = widget.imageUrl;
                      // String categoryName = await viewModel
                      //     .getCategoryNameById(widget.selectedCategoryId);

                      setLoading(true);

                      // Import the VideoProcessorService
                      final videoProcessor = VideoProcessorService();
                      //if centered image template then use this..
                      bool isCentered = viewModel.showLeaderPhotos == false &&
                          viewModel.isVideoCategory &&
                          viewModel.selectedNormalIndexVideo == 0;
                      // Process video with overlay
                      final processedVideoPath =
                          await videoProcessor.processVideoWithOverlay(
                        videoUrl: widget.imageUrl,
                        uiController: !isVideo ? _controller : _Stripcontroller,
                        userPhotoController: _userscreenshotController,
                        isCenteredImage: isCentered,
                        onProgress: () {
                          // Show progress indicator or update UI
                          //debugPrint('Processing video...');
                          // Make sure loading indicator is still visible
                          setLoading(true);
                        },
                        onProcessingStep: (step) {
                          // Forward the processing step message
                          viewModel.notifyListeners();
                          // Make sure loading indicator is still visible
                          setLoading(true);
                        },
                      );
                      setLoading(false);
                      print(widget.imageUrl.runtimeType);
                      print(processedVideoPath.runtimeType);
                      await DownloadShareImage()
                          .saveLocalVideoToDownloads(processedVideoPath);
                      // For videos, download directly to gallery with toast
                      // await DownloadShareImage().downloadVideoWithToast(imageUrl: processedVideoPath);
                    } else {
                      // For images, use screenshot method
                      // await DownloadShareImage(controller: _controller)
                      //     .downloadPremiumScreenshot();
                      await DownloadShareImage()
                          .nonPremiumShare(imageUrl: widget.imageUrl);
                    }
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PremiumView(
                          // issharewithphoto: false,
                          imageUrl: widget.imageUrl,
                          isPoster:
                              !widget.imageUrl.startsWith('https://video'),
                          isTestUser: false,
                          isBirthday: widget.isBirthDay,
                          birthdayName: _nameController.text,
                          birthdayPhoto: _selectedImagePath,
                          // coordinates: widget.coordinates,
                          // postType: widget.postType,
                        ),
                      ),
                    );
                  }
                },
              ),
              ElevatedButton.icon(
                icon: Icon(Icons.download),
                label: Text('Download Poster/Video'),
                onPressed: () async {
                  // await viewModel.conditionalButtonClick1(
                  //   controller:
                  //       widget.isPoster ? _controller : _Stripcontroller,
                  //   context: context,
                  //   imageUrl: widget.imageUrl,
                  //   premiumStatus: widget.premiumStatus,
                  //   isTestUser: false,
                  //   isPoster: widget.isPoster,
                  //   setLoading: setLoading,
                  //   userController: _userscreenshotController,
                  //   isBirthday: widget.isBirthDay,
                  //   birthdayPhoto: _selectedImagePath,
                  //   birthdayName: _nameController.text,
                  // );
                  // Implement email functionality here
                  Navigator.pop(context);
                  if (widget.isBirthDay != null) {
                    if (_selectedImagePath == null &&
                        _nameController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Add Birthday Photo and Enter name')),
                      );
                      Navigator.pop(context);
                    }
                  }

                  if (widget.premiumStatus) {
                    // Check if it's a video URL and handle accordingly
                    if (widget.imageUrl.startsWith('https://video')) {
                      bool isVideo =
                          widget.imageUrl.startsWith('https://video');

                      // // Determine media type and track Mixpanel event
                      // String mediaType = isVideo ? 'video' : 'image';
                      // String mediaUrl = widget.imageUrl;
                      // String categoryName = await viewModel
                      //     .getCategoryNameById(widget.selectedCategoryId);
                      //debugPrint(widget.mixpanelScreenName);
                      //debugPrint(categoryName);
                      // Track the share event with Mixpanel

                      setLoading(true);

                      // Import the VideoProcessorService
                      final videoProcessor = VideoProcessorService();

                      bool isCentered = viewModel.showLeaderPhotos == false &&
                          viewModel.isVideoCategory &&
                          viewModel.selectedNormalIndexVideo == 0;
                      // Process video with overlay
                      final processedVideoPath =
                          await videoProcessor.processVideoWithOverlay(
                        videoUrl: widget.imageUrl,
                        uiController: !isVideo ? _controller : _Stripcontroller,
                        userPhotoController: _userscreenshotController,
                        isCenteredImage: isCentered,
                        onProgress: () {
                          // Show progress indicator or update UI
                          //debugPrint('Processing video...');
                          // Make sure loading indicator is still visible
                          setLoading(true);
                        },
                        onProcessingStep: (step) {
                          // Forward the processing step message
                          viewModel.notifyListeners();
                          // Make sure loading indicator is still visible
                          setLoading(true);
                        },
                      );
                      setLoading(false);
                      print(widget.imageUrl.runtimeType);
                      print(processedVideoPath.runtimeType);
                      await DownloadShareImage()
                          .saveLocalVideoToDownloads(processedVideoPath);
                      // For videos, download directly to gallery with toast
                      // await DownloadShareImage().downloadVideoWithToast(imageUrl: processedVideoPath);
                    } else {
                      // For images, use screenshot method
                      await DownloadShareImage(controller: _controller)
                          .downloadPremiumScreenshot();
                    }
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PremiumView(
                          // issharewithphoto: false,
                          imageUrl: widget.imageUrl,
                          isPoster:
                              !widget.imageUrl.startsWith('https://video'),
                          isTestUser: false,
                          isBirthday: widget.isBirthDay,
                          birthdayName: _nameController.text,
                          birthdayPhoto: _selectedImagePath,
                          // coordinates: widget.coordinates,
                          // postType: widget.postType,
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future removeBackground(XFile? image, bool? leader) {
    ThemeData themeData = Theme.of(context);
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return StreamBuilder(
              stream: PhotoBackgroundRemoval().executeEverything(image),
              builder: (context, snapshot) {
                print(snapshot.data);
                return AlertDialog(
                  backgroundColor: Colors.white,
                  title: Text(
                    'Removing background, please wait..',
                    textAlign: TextAlign.center,
                  ),
                  content: SingleChildScrollView(
                    child: ListBody(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Container(width: 300, child: snapshot.data),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    snapshot.connectionState == ConnectionState.done
                        ? PrimaryButton(
                            isEnabled: true,
                            isLoading: false,
                            onTap: () {
                              Navigator.pop(context);
                            },
                            label: 'Add Image',
                            color: themeData.colorScheme.primary,
                          )
                        : Center(child: CircularProgressIndicator()),
                  ],
                );
              });
        });
  }
}
