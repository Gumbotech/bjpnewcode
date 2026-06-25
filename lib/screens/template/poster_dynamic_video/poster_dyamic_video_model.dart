import 'dart:io';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stacked/stacked.dart';

class PosterDynamicVideoViewModel extends ReactiveViewModel {
  static final ImagePicker _imagePicker = ImagePicker();
  TemplatesViewModel? _viewm;

  final Map<String, String> _customTextContent = {};
  final Map<String, ImageProvider?> _customImages = {};
  final Map<String, String> _imagePaths = {};
  String? _currentEditingElementKey;
  String? _currentPostId;
  PosterData? _posterData;

  late SharedPreferences _prefs;

  CachedVideoPlayerPlusController? _videoController;
  CachedVideoPlayerPlusController? get videoController => _videoController;

  // Configuration: Predefined Fields Mapping
  Map<String, _PredefinedFieldConfig> _predefinedFieldMap = {};

  Future<void> initialize(
      String postId, PosterData posterData, TemplatesViewModel? viewModel) async {
    _currentPostId = postId;
    _posterData = posterData;
    _videoController = null;
    if (viewModel != null) _viewm = viewModel;
    _prefs = await SharedPreferences.getInstance();

    // Initialize predefined field map with SharedPreferences
    _predefinedFieldMap = {
      'nameBox': _PredefinedFieldConfig(
        getValue: () => _prefs.getString("Name"),
        saveValue: (val) async => await _prefs.setString("Name", val),
      ),
      'phoneBox': _PredefinedFieldConfig(
        getValue: () => _prefs.getString("number"),
        saveValue: (val) async => await _prefs.setString("number", val),
      ),
      'emailBox': _PredefinedFieldConfig(
        getValue: () => _prefs.getString("email"),
        saveValue: (val) async {}, // Placeholder as per requirement
      ),
    };

    notifyListeners();
  }

  void setVideoController(CachedVideoPlayerPlusController controller) {
    if (_videoController == controller) return;
    _videoController = controller;
    notifyListeners();
  }

  String? getTextContent(String key) {
    if (_posterData?.isBirthday == true && key == "nameBox") {
      return null;
    }
    if (_predefinedFieldMap.containsKey(key)) {
      final value = _predefinedFieldMap[key]!.getValue();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return _customTextContent[key];
  }

  Future<void> _updateTextContent(String key, String value) async {
    if (_predefinedFieldMap.containsKey(key)) {
      // Update SharedPreferences
      await _predefinedFieldMap[key]!.saveValue(value);
      notifyListeners();
    } else {
      // Update Local Custom Text
      if (value.trim().isNotEmpty) {
        _customTextContent[key] = value.trim();
      } else {
        _customTextContent.remove(key);
      }
      notifyListeners();
    }
  }

  ImageProvider? getCustomImage(String key) => _customImages[key];

  void onElementTapped(
      String key, PosterElement element, BuildContext context) {
    if (element.mediaType == 'TEXT') {
      final currentText = getTextContent(key) ?? element.placeHolder ?? '';
      _showTextEditDialog(key, currentText, context);
    } else if (element.mediaType == 'IMAGE') {
      _pickImage(key);
    }
  }

  void _showTextEditDialog(
      String key, String currentText, BuildContext context) {
    final controller = TextEditingController(text: currentText);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Text"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Enter Text",
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          minLines: 1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              _updateTextContent(key, controller.text);
              Navigator.of(context).pop();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(String elementKey) async {
    _currentEditingElementKey = elementKey;
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        _customImages[elementKey] = FileImage(File(picked.path));
        _imagePaths[elementKey] = picked.path;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
    } finally {
      _currentEditingElementKey = null;
    }
  }

  BoxCoordinates elementPositionToBoxCoordinates(
    ElementPosition? pos,
    double refWidth,
    double refHeight,
  ) {
    if (pos == null) {
      return BoxCoordinates(
          topLeftX: 0, topLeftY: 0, bottomRightX: 100, bottomRightY: 100);
    }
    return BoxCoordinates(
      topLeftX: pos.topLeftX?.toDouble(),
      topLeftY: pos.topLeftY?.toDouble(),
      bottomRightX: pos.bottomRightX?.toDouble(),
      bottomRightY: pos.bottomRightY?.toDouble(),
    );
  }

  NameBoxStyleData getElementStyle(PosterElement element) {
    return NameBoxStyleData(
      _hexToColor(element.style?.fontColor) ?? Colors.black,
      _hexToColor(element.style?.borderColor) ?? Colors.white,
    );
  }

  double calculateFontSize(
    double renderedHeight,
    double posterHeight,
    ElementPosition? position,
    BuildContext context,
  ) {
    if (position == null) return 16.0;
    final h = (position.bottomRightY ?? 270) - (position.topLeftY ?? 222);
    final scaleFactor = MediaQuery.of(context).textScaleFactor.clamp(0.85, 1.15);
    return h * 0.7 * (renderedHeight / posterHeight) * scaleFactor;
  }

  Color? _hexToColor(String? hexString) {
    if (hexString == null || hexString.isEmpty) return null;
    hexString = hexString.replaceAll('#', '');
    if (hexString.length == 6) {
      hexString = 'FF$hexString';
    }
    if (hexString.length == 8) {
      return Color(int.parse('0x$hexString'));
    }
    return null;
  }

  Color? hexToColor(String? hex) {
    return _hexToColor(hex);
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [];
}

class PosterSize {
  final double width;
  final double height;
  const PosterSize(this.width, this.height);
}

class NameBoxStyleData {
  final Color textColor;
  final Color borderColor;
  const NameBoxStyleData(this.textColor, this.borderColor);
}

class BoxCoordinates {
  final double? topLeftX;
  final double? topLeftY;
  final double? bottomRightX;
  final double? bottomRightY;
  BoxCoordinates({this.topLeftX, this.topLeftY, this.bottomRightX, this.bottomRightY});
}

class _PredefinedFieldConfig {
  final String? Function() getValue;
  final Future<void> Function(String value) saveValue;

  _PredefinedFieldConfig({required this.getValue, required this.saveValue});
}
