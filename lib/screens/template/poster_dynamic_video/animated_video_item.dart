import 'dart:io';
import 'dart:typed_data';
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
    return const AssetImage('Asset/Images/RemoveBackground.jpg');
  }

  Future<void> _handleShare() async {
    if (_isProcessing) return;
    
    final prefs = await SharedPreferences.getInstance();
    final int? selectedId = prefs.getInt('SelectedID');
    if (selectedId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload your photo first to share.')),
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
        userController: ScreenshotController(), // Required but unused for ANIMATED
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

  @override
  Widget build(BuildContext context) {
    final postType = widget.posterData.postType ?? '';
    final mediaType = widget.posterData.mediaType ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildContent(postType, mediaType),
        if (widget.isEditable) ...[
          const SizedBox(height: 8),
          _buildActionBar(),
        ],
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
        userImageBuilder: (_) => const SizedBox(),
      );
    }

    if (postType == 'FRAME' || postType == 'Frame') {
      return FrameWidget(
        imageUrl: widget.posterData.url,
        backgroundurl: widget.posterData.backgroundUrl ?? '',
        isHttp: true,
        postType: postType,
        viewModel: widget.viewModel,
        userImageBuilder: (_) => const SizedBox(),
      );
    }

    if (mediaType == 'VIDEO' || widget.posterData.url.startsWith('https://video') || widget.posterData.url.endsWith('.mp4')) {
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

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isProcessing)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 4),
                Text(_processingStep, style: const TextStyle(fontSize: 12)),
              ],
            )
          else
            ElevatedButton.icon(
              onPressed: widget.premiumStatus ? _handleShare : _showPremiumPrompt,
              icon: const Icon(Icons.share),
              label: const Text('Share'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showPremiumPrompt() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Upgrade to Premium to share animated posters!'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
