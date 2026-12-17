import 'dart:io';
import 'dart:typed_data';
import 'package:bjpnew/global/customloader.dart';
import 'package:bjpnew/global/framedata.dart';
import 'package:bjpnew/global/posterdata.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/poster_dynamic_video_view.dart';
import 'package:bjpnew/screens/template/template_right_1.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/services/user_image_operations.dart';
import 'package:bjpnew/widgets/video_widget_new.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bjpnew/services/photo_background_removal.dart';
import 'package:bjpnew/global/primary_button.dart';
import 'package:bjpnew/global/CustomSecondaryButton.dart';
import 'package:bjpnew/screens/template/edit_poster_button.dart';
import 'package:bjpnew/screens/edit-profile-mvvm/edit_profile_view.dart';
import 'package:bjpnew/utils/utils.dart';
import 'package:bjpnew/services/download_share_image.dart';
import 'package:bjpnew/screens/premium-screen-mvvm/phonepe_premiumview.dart';

class AnimatedVideoItem extends StatefulWidget {
  final PosterData posterData;
  final bool premiumStatus;
  final TemplatesViewModel viewModel;
  final bool isEditable;

  const AnimatedVideoItem({
    super.key,
    required this.posterData,
    required this.premiumStatus,
    required this.viewModel,
    this.isEditable = true,
  });

  @override
  State<AnimatedVideoItem> createState() => _AnimatedVideoItemState();
}

class _AnimatedVideoItemState extends State<AnimatedVideoItem> {
  final ScreenshotController _animController = ScreenshotController();
  final ScreenshotController _staticController = ScreenshotController();

  bool _isProcessing = false;
  String _processingStep = '';

  Future<ImageProvider> _getUserImageProvider() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? selectedId = prefs.getInt('SelectedID');
      if (selectedId != null) {
        final file = await UserImage().returnSelectedUserImage(selectedId);
        return FileImage(file);
      }
    } catch (e) {
      debugPrint('AnimatedVideoItem: Error loading user image: $e');
    }
    return const AssetImage('Asset/Images/db_remove_bg.jpg');
  }

  Future<void> _changeUserPhoto() async {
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
                      var changedImage =
                          await widget.viewModel.userImageChange(context);
                      if (changedImage != null) {
                        await _removeBackground(changedImage);
                        setState(() {});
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
                      returnedUserAddress =
                          returnedUserAddress.reversed.toList();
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
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.setInt('SelectedID', index);
                                Navigator.pop(context);
                                setState(() {});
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
                                    height: MediaQuery.of(context).size.height *
                                        0.25,
                                    width: MediaQuery.of(context).size.height *
                                        0.25,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: Colors.grey,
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
                                          MediaQuery.of(context).size.height *
                                              0.17,
                                      width: MediaQuery.of(context).size.width *
                                          0.17,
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
                      var changedImage =
                          await widget.viewModel.userImageChange(context);
                      if (changedImage != null) {
                        await _removeBackground(changedImage);
                        setState(() {});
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
                      _showImageSizeBottomSheet();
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

  void _showImageSizeBottomSheet() {
    double initialSliderValue = (widget.viewModel.imageSizeFactor - 1.0) * 100;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: const EdgeInsets.all(16),
              height: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Adjust Image Size',
                      style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('-30%', style: TextStyle(fontSize: 16)),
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
                          onChangeEnd: (newValue) {
                            widget.viewModel
                                .changeImageSize(newValue.clamp(-30.0, 30.0));
                            this.setState(() {});
                          },
                        ),
                      ),
                      const Text('+30%', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future _removeBackground(XFile? image) {
    ThemeData themeData = Theme.of(context);
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StreamBuilder(
          stream: PhotoBackgroundRemoval().executeEverything(image),
          builder: (context, snapshot) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'Removing background, please wait..',
                textAlign: TextAlign.center,
              ),
              content: SingleChildScrollView(
                child: ListBody(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: SizedBox(width: 300, child: snapshot.data),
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
                          setState(() {});
                        },
                        label: 'Add Image',
                        color: themeData.colorScheme.primary,
                      )
                    : const Center(child: CircularProgressIndicator()),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showUpEditPoster() async {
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
                      Navigator.pop(context);
                      _showUploadLogoDialog();
                    },
                    text: 'Add More Leader Photo',
                  ),
                  const SizedBox(width: 10),
                  EditButtons(
                    width: MediaQuery.of(context).size.width * 0.4,
                    onTap: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProfileView(
                            isHome: true,
                            onDetailsSaved: () {
                              setState(() {});
                            },
                          ),
                        ),
                      );
                    },
                    text: 'Edit Profile',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  EditButtons(
                    width: MediaQuery.of(context).size.width * 0.5,
                    onTap: () {
                      Navigator.pop(context);
                      _showNamePlateDesigns();
                    },
                    text: 'Change Name Plate',
                  ),
                  const SizedBox(width: 10),
                  EditButtons(
                    width: MediaQuery.of(context).size.width * 0.4,
                    onTap: () async {
                      Navigator.pop(context);
                      _changeUserPhoto();
                    },
                    text: 'Change Your Photo',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  EditButtons(
                    width: MediaQuery.of(context).size.width * 0.4,
                    onTap: () async {
                      Navigator.pop(context);
                      _showImageSizeBottomSheet();
                    },
                    text: 'Change Image size',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showUploadLogoDialog() async {
    var image = widget.viewModel.imageData;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, StateSetter setState) {
          return Container(
            padding: const EdgeInsets.all(16.0),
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
                        children: const [
                          Text(
                            'Add Leader Photo',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            '(Limit 10 Leaders)',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey, width: 3.0),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () async {
                            await widget.viewModel.addMultiLogos();
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      const SizedBox(width: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                                const Color.fromARGB(255, 231, 231, 231),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Done",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  if (image != null)
                    SizedBox(
                      height: 180,
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 3,
                          mainAxisSpacing: 2,
                        ),
                        itemCount: image.length,
                        itemBuilder: (BuildContext context, int index) {
                          File imagePath = File(image[index]);
                          return FutureBuilder<bool>(
                            future:
                                widget.viewModel.isSelectedlocator(imagePath),
                            builder: (context, snapshot) {
                              bool isSelected = snapshot.data ?? false;
                              return GestureDetector(
                                onTap: () async {
                                  if (isSelected) {
                                    widget.viewModel.removeImage(image[index]);
                                  } else {
                                    widget.viewModel.addImage(image[index]);
                                  }
                                  widget.viewModel.notifyListeners();
                                  this.setState(() {});
                                  setState(() {});
                                },
                                child: Container(
                                  height: 80,
                                  width: 80,
                                  margin: const EdgeInsets.only(right: 5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: FileImage(imagePath),
                                      fit: BoxFit.cover,
                                    ),
                                    border: isSelected
                                        ? Border.all(
                                            color: Colors.green, width: 3.0)
                                        : null,
                                  ),
                                  child: Stack(
                                    children: [
                                      if (isSelected)
                                        Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.green,
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> _showNamePlateDesigns() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                "Select Another Name Plate Design",
                style: TextStyle(fontSize: 20),
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                height: 400,
                child: ListView.builder(
                  itemCount: widget.viewModel.images.length,
                  itemBuilder: (context, index) {
                    bool isSelected = widget.viewModel.selectedIndex == index;
                    return GestureDetector(
                      onTap: () {
                        widget.viewModel.selectIndex(index);
                        Navigator.pop(context);
                        setState(() {});
                      },
                      child: Container(
                        margin: const EdgeInsets.all(8.0),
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
                                Image.asset(widget.viewModel.images[index]),
                                if (isSelected)
                                  const Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                  )
                                else
                                  const Positioned(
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

  Future<void> _handleShare() async {
    if (_isProcessing) return;

    final prefs = await SharedPreferences.getInstance();
    final int? selectedId = prefs.getInt('SelectedID');
    if (selectedId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please upload your photo first to share.')),
        );
      }
      return;
    }

    setState(() {
      _isProcessing = true;
      _processingStep = 'Preparing...';
    });

    try {
      await widget.viewModel.conditionalButtonClick1(
        controller: _staticController,
        context: context,
        premiumStatus: widget.premiumStatus,
        isPoster: false,
        imageUrl: widget.posterData.url,
        isTestUser: false,
        setLoading: (loading) {
          if (mounted) {
            setState(() {
              _isProcessing = loading;
            });
          }
        },
        userController:
            ScreenshotController(), // Required but unused for ANIMATED
        animController: _animController,
        staticController: _staticController,
        posterData: widget.posterData,
        onProcessingStep: (step) {
          if (mounted) {
            setState(() {
              _processingStep = step;
            });
          }
        },
      );
    } catch (e) {
      debugPrint('AnimatedVideoItem: Share error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingStep = '';
        });
      }
    }
  }

  Future<void> _handleDownload() async {
    if (_isProcessing) return;

    final prefs = await SharedPreferences.getInstance();
    final int? selectedId = prefs.getInt('SelectedID');
    if (selectedId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please upload your photo first to download.')),
        );
      }
      return;
    }

    setState(() {
      _isProcessing = true;
      _processingStep = 'Preparing...';
    });

    try {
      final currController = _staticController;
      File? result = await widget.viewModel.generateAnimatedPoster(
        posterData: widget.posterData,
        currController: currController,
        animController: _animController,
      );
      final processedVideoPath = result?.path ?? '';
      if (processedVideoPath.isNotEmpty) {
        setState(() {
          _processingStep = 'Saving video...';
        });
        await DownloadShareImage()
            .saveLocalVideoToDownloads(processedVideoPath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Video saved to Downloads successfully!')),
          );
        }
      } else {
        throw Exception('Failed to generate video path');
      }
    } catch (e) {
      debugPrint('AnimatedVideoItem: Download error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingStep = '';
        });
      }
    }
  }

  void _showDownloadShareDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Poster Share or Download',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Share Without Photo'),
                onPressed: () async {
                  Navigator.pop(context);
                  if (widget.premiumStatus) {
                    await DownloadShareImage()
                        .shareVideo(widget.posterData.url);
                  } else {
                    _showPremiumPrompt();
                  }
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.download),
                label: const Text('Download Poster/Video'),
                onPressed: () async {
                  Navigator.pop(context);
                  if (widget.premiumStatus) {
                    _handleDownload();
                  } else {
                    _showPremiumPrompt();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget returnUploadPhoto(
      TemplatesViewModel viewModel, VoidCallback onloaded) {
    return CustomSecondaryButton(
      showIcon: false,
      leadingIcon: 'download',
      bgcolor: Colors.grey,
      onPressed: () async {
        _showUpEditPoster();
      },
      buttonText: "Edit Poster - Profile, Design, Leader photo",
      buttonColor: Colors.black,
    );
  }

  Widget returnCTA(TemplatesViewModel viewModel, VoidCallback onloaded) {
    final bool isAnimated = widget.posterData.postType == 'ANIMATED';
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
                      isEnabled: !_isProcessing,
                      isLoading:
                          _isProcessing && _processingStep.contains('Share'),
                      onTap: () async {
                        if (widget.premiumStatus) {
                          _handleShare();
                        } else {
                          _showPremiumPrompt();
                        }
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
                            _showDownloadShareDialog();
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
              if (!isAnimated) ...[
                const SizedBox(height: 12),
                if (_isProcessing)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 4),
                        Text(
                          _processingStep,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: returnUploadPhoto(viewModel, onloaded)),
                    ],
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postType = widget.posterData.postType ?? '';
    final mediaType = widget.posterData.mediaType ?? '';

    return Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContent(postType, mediaType),
            if (widget.isEditable) ...[
              const SizedBox(height: 8),
              returnCTA(widget.viewModel, () => setState(() {})),
            ],
          ],
        ),
        if (_isProcessing)
          Positioned.fill(
            child: CustomLoader(
              message: 'Processing Video..',
              processingStep: _processingStep,
            ),
          ),
      ],
    );
  }

  Widget _buildContent(String postType, String mediaType) {
    if (postType == 'ANIMATED') {
      return PosterDynamicVideoView(
        key: ValueKey(widget.posterData.postid ?? widget.posterData.url),
        posterData: widget.posterData,
        animController: _animController,
        staticController: _staticController,
        templatesViewModel: widget.viewModel,
        posterImage: _getUserImageProvider(),
        onImageTap: _changeUserPhoto,
        premiumStatus: widget.premiumStatus,
        editable: widget.isEditable,
      );
    }

    if (postType == 'CUSTOM') {
      return PosterWidget(
        imageUrl: widget.posterData.url,
        isHttp: widget.posterData.url.startsWith('http'),
        postType: postType,
        coordinates: widget.posterData.coordinates ?? {},
        viewModel: widget.viewModel,
        posterData: widget.posterData,
        onTextTap: () {
          if (widget.isEditable) _showUpEditPoster();
        },
        userImageBuilder: (viewModel) => FutureBuilder<ImageProvider>(
          future: _getUserImageProvider(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return GestureDetector(
                onTap: _changeUserPhoto,
                child: Image(
                  image: snapshot.data!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              );
            }
            return const SizedBox();
          },
        ),
      );
    }

    if (postType == 'FRAME' || postType == 'Frame') {
      return GestureDetector(
        onTap: _changeUserPhoto,
        child: FrameWidget(
          imageUrl: widget.posterData.url,
          backgroundurl: widget.posterData.backgroundUrl ?? '',
          isHttp: true,
          postType: postType,
          viewModel: widget.viewModel,
          userImageBuilder: (viewModel) {
            return FutureBuilder<ImageProvider>(
              future: _getUserImageProvider(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Image(
                    image: snapshot.data!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  );
                }
                return const SizedBox();
              },
            );
          },
        ),
      );
    }

    if (mediaType == 'VIDEO' ||
        widget.posterData.url.startsWith('https://video') ||
        widget.posterData.url.endsWith('.mp4')) {
      return TemplateVideoNew(
        postId: widget.posterData.postid ?? widget.posterData.url,
        videoUrl: widget.posterData.url,
        premiumStatus: widget.premiumStatus,
      );
    }

    return Template_right_1(
      imageUrl: widget.posterData.url,
      premiumStatus: widget.premiumStatus,
      showCTA: true,
      isPoster: true,
      selectedCategoryId: '',
      isHttp: widget.posterData.url.startsWith('http'),
      isHOme: true,
      isBottomsheet: true,
      viewModel: widget.viewModel,
    );
  }

  void _showPremiumPrompt() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PremiumView(
          imageUrl: widget.posterData.url,
          isPoster: false,
          isTestUser: false,
          posterData: widget.posterData,
          postType: widget.posterData.postType,
          coordinates: widget.posterData.coordinates,
          backgroundUrl: widget.posterData.backgroundUrl,
        ),
      ),
    );
  }
}
