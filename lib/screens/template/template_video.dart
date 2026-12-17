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
import 'package:bjpnew/screens/nameplate/fifth_name_plate.dart';
import 'package:bjpnew/screens/profile-mvvm/profile_viewmodel.dart';
import 'package:bjpnew/global/framedata.dart';
import 'package:bjpnew/global/posterdata.dart';
import 'package:bjpnew/screens/template/edit_poster_button.dart';
import 'package:bjpnew/screens/template/imageViewModel.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/poster_dynamic_video_view.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/widgets/video_widget_new.dart';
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
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:text_3d/text_3d.dart';

class Template_video extends StatefulWidget {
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
  final PosterData? posterData;
  final String? postType;
  final Map<String, dynamic>? coordinates;
  final String? backgroundUrl;

  const Template_video({
    Key? key,
    required this.isHttp,
    required this.isHOme,
    required this.imageUrl,
    this.viewModel,
    required this.isPoster,
    required this.premiumStatus,
    required this.showCTA,
    required this.selectedCategoryId,
    this.onImageAdded,
    this.isBottomsheet,
    this.isBirthDay,
    this.showLeaderPhotos,
    this.birthdayName,
    this.isBirthdayShare,
    this.birthdayPhoto,
    this.posterData,
    this.postType,
    this.coordinates,
    this.backgroundUrl,
  }) : super(key: key);

  @override
  State<Template_video> createState() => _Template_videoState();
}

class _Template_videoState extends State<Template_video> {
  final ScreenshotController _controller = ScreenshotController();
  final ScreenshotController _Stripcontroller = ScreenshotController();
  final ScreenshotController _userscreenshotController = ScreenshotController();
  final GlobalKey _stripKey = GlobalKey();
  bool _isLoading = false;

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
  void didUpdateWidget(covariant Template_video oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.birthdayName != widget.birthdayName) {
      _nameController.text = widget.birthdayName!;
      _displayedName = widget.birthdayName!;
      setState(() {});
    }

    if (oldWidget.birthdayPhoto != widget.birthdayPhoto) {
      _selectedImagePath = widget.birthdayPhoto;
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    viewm = widget.viewModel ?? viewm;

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
    log("Video category selected state check: " + str);

    var data = await viewm.fetchStateInfos();
    image = data['data'];

    int check = prefs.getInt('count') ?? 0;
    String checkstate = prefs.getString("checkstate") ?? '';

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

  Widget _buildMediaContent() {
    return TemplateVideoNew(
      postId: widget.posterData?.postid ?? widget.imageUrl,
      videoUrl: widget.imageUrl,
      premiumStatus: widget.premiumStatus,
    );
  }

  var matchedData = [];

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

  GlobalKey imageKey = GlobalKey();
  Color bottomColor = Colors.grey;

  Future<void> _pickBottomColor() async {
    try {
      final http.Response response = await http.get(Uri.parse(widget.imageUrl));
      final Uint8List imageData = response.bodyBytes;
      final img.Image? decodedImage = img.decodeImage(imageData);

      if (decodedImage != null) {
        final img.Pixel bottomRightPixel = decodedImage.getPixel(
          decodedImage.width - 1,
          decodedImage.height - 1,
        );

        setState(() {
          bottomColor = Color.fromARGB(
            bottomRightPixel.a.toInt(),
            bottomRightPixel.r.toInt(),
            bottomRightPixel.g.toInt(),
            bottomRightPixel.b.toInt(),
          );
        });
      }
    } catch (e) {
      print("Expected silence: bottom-right color pick skipped for video template");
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
      bool isVideo = (widget.imageUrl.startsWith('https://video') ||
          widget.imageUrl.toLowerCase().endsWith('.mp4'));

      setShareButtonLoading(true);
      if (isVideo) {
        setLoading(true);
        setProcessingStep("Preparing video...");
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
        coordinates: widget.coordinates,
        postType: widget.postType,
        posterData: widget.posterData,
        backgroundUrl: widget.backgroundUrl,
        onProcessingStep: (step) {
          setProcessingStep(step);
          if (!_isLoading && isVideo) {
            setLoading(true);
          }
        },
      );

      await Future.delayed(Duration(milliseconds: 800));
      setLoading(false);
      setShareButtonLoading(false);
    } catch (e) {
      setLoading(false);
      setShareButtonLoading(false);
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

  Widget getSelectedTemplate(TemplatesViewModel viewModel) {
    if (widget.isBirthDay != null && widget.isBirthDay!) {
      return SizedBox();
    }
    switch (viewModel.selectedIndex) {
      case 0:
        return FirstNamePlate(viewModel: viewModel, fontfamily: viewModel.selectedFontFamily);
      case 1:
        return Secondnameplate(viewModel: viewModel, fontfamily: viewModel.selectedFontFamily);
      case 2:
        return ThirdNamePlate(viewModel: viewModel, color: bottomColor, fontfamily: viewModel.selectedFontFamily);
      case 3:
        return FourthNamePlate(viewModel: viewModel, isfourth: false, fontfamily: viewModel.selectedFontFamily);
      case 4:
        return FourthNamePlate(viewModel: viewModel, isfourth: true, fontfamily: viewModel.selectedFontFamily);
      case 5:
        return FifthNamePlate(
          viewModel: viewModel,
          logo: 'Asset/Political Logos/db_bjp_logo.png',
          color: viewModel.getPartyColor(),
          fontfamily: viewModel.selectedFontFamily,
        );
      default:
        return ThirdNamePlate(viewModel: viewModel, fontfamily: viewModel.selectedFontFamily);
    }
  }

  Widget getUserImageByNamePlateWrapper(TemplatesViewModel viewModel) {
    return Positioned(
      right: 0,
      bottom: viewModel.getHeightForNamePlate(context),
      child: Screenshot(
        controller: _userscreenshotController,
        child: GestureDetector(
          onTap: () async {
            showCustomDialog(context, viewModel, _rebuildUI);
          },
          child: FutureBuilder(
            future: viewModel.leaderImage(),
            builder: (context, snapshot) {
              return Container(
                alignment: Alignment.bottomRight,
                height: MediaQuery.of(context).size.height *
                    0.2 *
                    viewModel.imageSizeFactor,
                width: MediaQuery.of(context).size.width *
                    0.37 *
                    viewModel.imageSizeFactor,
                child: snapshot.data,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget politicalTemplate_id_left1(
      TemplatesViewModel viewModel, VoidCallback onloaded) {
    log("Video URL: " + widget.imageUrl);
    List<dynamic> imageData = viewModel.imageData;
    String? firstImage = imageData.isNotEmpty ? imageData.first : null;
    List<dynamic>? remainingImages =
        imageData.length > 1 ? imageData.sublist(1) : null;

    return Column(
      children: [
        Column(
          children: [
            Screenshot(
              controller: _controller,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 2),
                  color: Colors.white,
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    ClipRRect(
                      clipBehavior: Clip.hardEdge,
                      child: _buildMediaContent(),
                    ),
                    if (widget.isBirthDay == null &&
                            widget.showLeaderPhotos != null &&
                            widget.showLeaderPhotos! ||
                        widget.isBirthDay == false ||
                        viewModel.showLeaderPhotos)
                      Row(
                        children: [
                          Container(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: MediaQuery.of(context).size.height * 0.08,
                                  maxWidth: MediaQuery.of(context).size.width,
                                ),
                                child: (firstImage != null &&
                                        (widget.isBirthDay == null ||
                                            widget.isBirthDay == false) &&
                                        viewModel.showLeaderPhotos)
                                    ? ListView(
                                        scrollDirection: Axis.horizontal,
                                        shrinkWrap: true,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 5),
                                            child: CircleAvatar(
                                              radius: 25,
                                              backgroundImage: FileImage(File(firstImage)),
                                            ),
                                          ),
                                          if (remainingImages != null)
                                            ...remainingImages.map((imageUrl) {
                                              return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                                child: CircleAvatar(
                                                  radius: 20,
                                                  backgroundImage: FileImage(File(imageUrl)),
                                                ),
                                              );
                                            }).toList(),
                                        ],
                                      )
                                    : SizedBox(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (widget.isBirthDay != null && widget.isBirthDay!)
                      ..._buildBirthdayWidgets(),
                    Screenshot(
                      controller: _Stripcontroller,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 200),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            getSelectedTemplate(viewModel),
                            getUserImageByNamePlateWrapper(viewModel),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            widget.showCTA ? returnCTA(viewModel, _rebuildUI) : SizedBox(),
          ],
        ),
      ],
    );
  }

  String _displayedName = "Click to add a name";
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
              Navigator.of(context).pop();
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
              Navigator.of(context).pop();
            },
            child: Text('Done'),
          ),
        ],
      ),
    );
  }

  String? _selectedImagePath;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? selected = await _picker.pickImage(source: source);
    if (selected != null) {
      setState(() {
        _selectedImagePath = selected.path;
      });
    }
  }

  void _showImagePickerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Gallery'),
              onTap: () {
                _pickImage(ImageSource.gallery);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Camera'),
              onTap: () {
                _pickImage(ImageSource.camera);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBirthdayWidgets() {
    return [
      Positioned(
        top: 2,
        left: 2,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 2),
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  _showImagePickerDialog(context);
                },
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                    image: _selectedImagePath != null
                        ? DecorationImage(
                            image: FileImage(File(_selectedImagePath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImagePath == null
                      ? Icon(Icons.add_a_photo, size: 40, color: Colors.grey[700])
                      : null,
                ),
              ),
              const SizedBox(height: 5),
              GestureDetector(
                onTap: () {
                  _editName(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _displayedName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  void showCustomDialog(BuildContext context, TemplatesViewModel viewModel, VoidCallback onloaded) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Choose One Option',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Work-Sans',
                      fontWeight: FontWeight.w600,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      var changedImage = await viewModel.userImageChange(context);
                      if (changedImage != null) {
                        await removeBackground(changedImage, false);
                        widget.onImageAdded?.call();
                        onloaded();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: const Text(
                      "Change Photo",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: FutureBuilder(
                  future: UserImage().returnListFileAddress(),
                  builder: (BuildContext context, AsyncSnapshot snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      List<File> returnedUserAddress = snapshot.data;
                      returnedUserAddress = returnedUserAddress.reversed.toList();
                      return Container(
                        height: (MediaQuery.of(context).size.height * 0.25) *
                            snapshot.data.length,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          scrollDirection: Axis.vertical,
                          shrinkWrap: true,
                          itemCount: snapshot.data.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (BuildContext gridContext, int index) {
                            return GestureDetector(
                              onTap: () async {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setInt('SelectedID', index);
                                widget.onImageAdded?.call();
                                onloaded();
                                Navigator.pop(context);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Photo Updated'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.height * 0.25,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: Colors.grey,
                                        width: 3,
                                        strokeAlign: BorderSide.strokeAlignOutside,
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    clipBehavior: Clip.hardEdge,
                                    child: Image.file(
                                      returnedUserAddress[index],
                                      fit: BoxFit.contain,
                                      height: MediaQuery.of(context).size.height * 0.17,
                                      width: MediaQuery.of(context).size.width * 0.17,
                                      alignment: Alignment.topCenter,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Change User Photo'),
                    onPressed: () async {
                      Navigator.pop(context);
                      var changedImage = await viewModel.userImageChange(context);
                      if (changedImage != null) {
                        await removeBackground(changedImage, false);
                        widget.onImageAdded?.call();
                        onloaded();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.photo_size_select_large),
                    label: const Text('Change User Pic Size'),
                    onPressed: () {
                      Navigator.pop(context);
                      _showImageSizeBottomSheet(context, viewModel, onloaded);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
    int rows = (remainingImages.length / 4).ceil();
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
      leadingIcon: 'download',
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
        builder: (BuildContext sheetContext) {
          return Container(
            width: MediaQuery.of(sheetContext).size.width,
            height: MediaQuery.of(sheetContext).size.height * 0.35,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EditButtons(
                        width: MediaQuery.of(sheetContext).size.width * 0.5,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          _showUploadLogoDialog(
                              context, image, viewModel, onloaded);
                        },
                        text: 'Add More Leader Photo'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(sheetContext).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(sheetContext);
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
                        width: MediaQuery.of(sheetContext).size.width * 0.5,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _showNamePlateDesigns(context, viewModel, onloaded);
                        },
                        text: 'Change Name Plate'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(sheetContext).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          await profileImageGrid(context, profileViewModel, onloaded);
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
                        width: MediaQuery.of(sheetContext).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          _showFontTypeDesigns(context, viewModel, onloaded);
                        },
                        text: 'Change Font Type'),
                    SizedBox(
                      width: 10,
                    ),
                    EditButtons(
                        width: MediaQuery.of(sheetContext).size.width * 0.4,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          _showImageSizeBottomSheet(context, viewModel, onloaded);
                        },
                        text: 'Change Image size')
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                EditButtons(
                    width: MediaQuery.of(sheetContext).size.width * 0.4,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      showfontsize(context, viewModel);
                      widget.onImageAdded?.call();
                      onloaded();
                    },
                    text: 'Change Font size')
              ],
            ),
          );
        });
  }

  Future<void> _showFontTypeDesigns(BuildContext context,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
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
                  DropdownButton<String>(
                    value: viewModel.selectedFontFamily,
                    items: fontFamilies.map((font) {
                      return DropdownMenuItem<String>(
                        value: font,
                        child: Text(
                          font,
                          style: TextStyle(fontFamily: font, fontSize: 20),
                        ),
                      );
                    }).toList(),
                    onChanged: (newFont) {
                      if (newFont != null) {
                        viewModel.updateFontFamily(newFont);
                        widget.onImageAdded?.call();
                        onloaded();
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
      BuildContext context, ProfileViewModel profileViewModel, VoidCallback onloaded) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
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
                        widget.onImageAdded?.call();
                        onloaded();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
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
                      returnedUserAddress = returnedUserAddress.reversed.toList();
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
                                profileViewModel.prefs.setInt('SelectedID', index);
                                widget.onImageAdded?.call();
                                onloaded();
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text('Photo Updated'),
                                  duration: Duration(seconds: 1),
                                ));
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    height: (MediaQuery.of(context).size.height * 0.25),
                                    width: (MediaQuery.of(context).size.height * 0.25),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: profileViewModel.selectedID == index
                                            ? Colors.green
                                            : Colors.grey,
                                        width: 3,
                                        strokeAlign: BorderSide.strokeAlignOutside,
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    clipBehavior: Clip.hardEdge,
                                    child: Image.file(
                                      returnedUserAddress[index],
                                      fit: BoxFit.contain,
                                      height: (MediaQuery.of(context).size.height * 0.17),
                                      width: (MediaQuery.of(context).size.width * 0.17),
                                      alignment: Alignment.topCenter,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: profileViewModel.selectedID == index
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
    return matchedData.indexOf(imageUrl) + 1;
  }

  String normalizeData(String data) {
    if (data.startsWith('File: ')) {
      data = data.replaceFirst('File: ', '');
    }
    data = data.replaceAll("'", "");
    return data.trim();
  }

  Future<void> _showUploadLogoDialog(BuildContext context, var data,
      TemplatesViewModel viewModel, VoidCallback onloaded) async {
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
                        width: MediaQuery.of(context).size.width * 0.13,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey, width: 3.0),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () async {
                            await viewModel.addMultiLogos();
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
                              backgroundColor: Color.fromARGB(255, 231, 231, 231),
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
                  widget.isBirthDay == true
                      ? CheckboxListTile(
                          title: Text("Show Leader Photos"),
                          value: viewModel.showLeaderPhotos,
                          onChanged: (bool? value) {
                            viewModel.setShowLeaderPhotos(value ?? false);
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
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 3,
                                mainAxisSpacing: 2,
                              ),
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: data.length,
                              itemBuilder: (BuildContext context, int index) {
                                File imagePath = File(data[index]);
                                return Column(
                                  children: [
                                    FutureBuilder<bool>(
                                        future: viewModel.isSelectedlocator(imagePath),
                                        builder: (context, snapshot) {
                                          bool isSelected = snapshot.data ?? false;

                                          return GestureDetector(
                                              onTap: () async {
                                                if (isSelected) {
                                                  viewModel.removeImage(data[index]);
                                                  widget.onImageAdded?.call();
                                                  onloaded();
                                                  showToast(context, "Photo has been removed !");
                                                  setState(() {});
                                                } else {
                                                  viewModel.addImage(data[index]);
                                                  widget.onImageAdded?.call();
                                                  onloaded();
                                                  showToast(context, "Photo has been added !");
                                                  setState(() {});
                                                }
                                                widget.onImageAdded?.call();
                                                viewModel.notifyListeners();
                                              },
                                              child: Container(
                                                  height: MediaQuery.of(context).size.height * 0.11,
                                                  width: MediaQuery.of(context).size.height * 0.11,
                                                  margin: EdgeInsets.only(right: 5),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    image: DecorationImage(
                                                      image: FileImage(imagePath),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  child: isSelected
                                                      ? Container(
                                                          decoration: BoxDecoration(
                                                            color: Colors.black.withOpacity(0.4),
                                                            shape: BoxShape.circle,
                                                          ),
                                                          child: Icon(
                                                            Icons.check,
                                                            color: Colors.white,
                                                            size: 30,
                                                          ),
                                                        )
                                                      : SizedBox()));
                                        }),
                                  ],
                                );
                              }),
                        ),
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
                        widget.onImageAdded?.call();
                        onloaded();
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
      BuildContext context, TemplatesViewModel viewModel, VoidCallback onloaded) {
    double initialSliderValue = (viewModel.imageSizeFactor - 1.0) * 100;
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('-30%', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Slider(
                            value: initialSliderValue.clamp(-30.0, 30.0),
                            min: -30,
                            max: 29.9,
                            divisions: 12,
                            label: '${initialSliderValue.round()}%',
                            onChanged: (newValue) {
                              setState(() {
                                initialSliderValue = newValue;
                              });
                            },
                            onChangeEnd: (newValue) async {
                              await viewModel.changeImageSize(newValue.clamp(-30.0, 30.0));
                              widget.onImageAdded?.call();
                              onloaded();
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
                      iconPath: 'Asset/Icons/db_whatsapp_share.svg',
                      isEnabled: true,
                      isLoading: _isShareButtonLoading,
                      onTap: () async {
                        String categoryName = await viewModel
                            .getCategoryNameById(widget.selectedCategoryId);

                        if (widget.isBirthDay != null) {
                          if (_selectedImagePath == null ||
                              _nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Add Birthday Photo and Enter name')),
                            );
                            return;
                          } else {
                            _handleShare(categoryName);
                            return;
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
                      padding: const EdgeInsets.only(left: 10),
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            showContactUsDialog(context, viewModel);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Icon(
                            Icons.download,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                      ),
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

  void showContactUsDialog(BuildContext parentContext, TemplatesViewModel viewModel) {
    showDialog(
      context: parentContext,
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
              widget.isBirthDay == true
                  ? SizedBox()
                  : ElevatedButton.icon(
                      icon: Icon(Icons.share),
                      label: Text('Share Without Photo'),
                      onPressed: () async {
                        Navigator.pop(context);
                        if (widget.isBirthDay != null) {
                          if (_selectedImagePath == null &&
                              _nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Add Birthday Photo and Enter name')),
                            );
                            return;
                          }
                        }
                        await DownloadShareImage()
                            .shareWithoutPhoto(imageUrl: widget.imageUrl);
                      },
                    ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: Icon(Icons.download),
                label: Text('Download Poster/Video'),
                onPressed: () async {
                  Navigator.pop(context);
                  if (widget.isBirthDay != null) {
                    if (_selectedImagePath == null &&
                        _nameController.text.isEmpty) {
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        SnackBar(
                            content: Text('Add Birthday Photo and Enter name')),
                      );
                      return;
                    }
                  }

                  if (widget.premiumStatus) {
                    bool isVideo =
                        widget.imageUrl.startsWith('https://video') ||
                            widget.imageUrl.toLowerCase().endsWith('.mp4');

                    if (isVideo) {
                      setLoading(true);
                      try {
                        File? file = await viewModel.generateVideoPoster(
                          url: widget.imageUrl,
                          currController: _Stripcontroller,
                          context: parentContext,
                        );
                        var processedVideoPath = file?.path ?? '';
                        setLoading(false);

                        await DownloadShareImage()
                            .saveLocalVideoToDownloads(processedVideoPath);
                      } catch (e) {
                        setLoading(false);
                        ScaffoldMessenger.of(parentContext).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Error saving video. Please try again.')),
                        );
                      }
                    } else {
                      await DownloadShareImage(controller: _controller)
                          .downloadPremiumScreenshot();
                    }
                  } else {
                    Navigator.push(
                      parentContext,
                      MaterialPageRoute(
                        builder: (context) => PremiumView(
                          imageUrl: widget.imageUrl,
                          isPoster: !(widget.imageUrl.startsWith('https://video') ||
                              widget.imageUrl.toLowerCase().endsWith('.mp4')),
                          isTestUser: false,
                          isBirthday: widget.isBirthDay,
                          birthdayName: _nameController.text,
                          birthdayPhoto: _selectedImagePath,
                          posterData: widget.posterData,
                          postType: widget.postType,
                          coordinates: widget.coordinates,
                          backgroundUrl: widget.backgroundUrl,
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
