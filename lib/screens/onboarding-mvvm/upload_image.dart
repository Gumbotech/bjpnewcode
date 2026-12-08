import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:bjpnew/global/custom_toast.dart';
import 'package:bjpnew/global/primary_button.dart';
import 'package:bjpnew/route/route.dart';
import 'package:bjpnew/route/route.gr.dart';
import 'package:bjpnew/screens/party-list/party_list_view.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';
import 'package:bjpnew/services/photo_background_removal.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UploadImage extends StatefulWidget {
  const UploadImage({super.key});

  @override
  State<UploadImage> createState() => _UploadImageState();
}

class _UploadImageState extends State<UploadImage> {
  TemplatesViewModel viewModel = TemplatesViewModel();
  var isload = false;
  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Upload Profile Image',
            style: TextStyle(
              fontSize: 24,
              fontFamily: 'Mukta',
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () async {
              var changedImage = await viewModel.userImageChange(context);
              if (changedImage != null) {
                await removeBackground(changedImage, false);
                setState(() {});
              }
            },
            child: FutureBuilder<Widget>(
                future: viewModel.leaderImage(),
                builder: (context, snapshot) {
                  final hasImage = viewModel.selectedID != null &&
                      snapshot.hasData &&
                      snapshot.data is Image;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            height: 168,
                            width: 168,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.shade100,
                              border: Border.all(
                                color: themeData.colorScheme.primary
                                    .withOpacity(0.45),
                                width: 2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: hasImage
                                ? snapshot.data!
                                : Icon(
                                    LucideIcons.userRound,
                                    size: 76,
                                    color: Colors.grey.shade400,
                                  ),
                          ),
                          Positioned(
                            bottom: 6,
                            right: 6,
                            child: Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: themeData.colorScheme.primary,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                hasImage ? LucideIcons.pencil : LucideIcons.plus,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        hasImage
                            ? 'Tap to change photo'
                            : 'Tap to upload profile photo',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  );
                }),
          ),
          SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: PrimaryButton(
              color: themeData.colorScheme.primary,
              label: 'Save and Continue',
              height: 52,
              isLoading: false,
              isEnabled: true,
              onTap: () async {
                int? selectedID = await SharedPreferences.getInstance()
                    .then((prefs) => prefs.getInt('SelectedID'));

                if (selectedID == null) {
                  showToast(context, "Upload Your Pic");
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PartyListView(),
                    ),
                  );
                }

                // AutoRouter.of(context).push(PartyListViewRoute());
              },
            ),
          ),
        ],
      ),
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
