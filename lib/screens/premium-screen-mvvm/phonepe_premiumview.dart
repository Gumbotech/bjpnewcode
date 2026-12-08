import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:bjpnew/screens/home-mvvm/home_viewmodel.dart';
import 'package:bjpnew/screens/settings-mvvm/pages/Terms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:bjpnew/route/route.gr.dart';
import 'package:bjpnew/screens/template/template_left_1.dart';
import 'package:bjpnew/screens/template/template_right_1.dart';
import 'package:stacked/stacked.dart';
import 'package:transparent_image/transparent_image.dart';

import 'package:bjpnew/services/user_image_operations.dart';
import 'premium_viewModel.dart';
import 'bharat_purchase_plans.dart';
import 'trial_page_withoutcard.dart';

import 'package:bjpnew/global/posterdata.dart';
import 'package:bjpnew/enums/media_type.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/animated_video_item.dart';
import 'package:bjpnew/screens/template/template_video.dart';
import 'package:bjpnew/screens/template/templates_viewModel.dart';

@RoutePage()
class PremiumView extends StatefulWidget {
  final String imageUrl;
  final bool isTestUser;
  final bool isPoster;
  final bool? isBirthday;
  final String? birthdayPhoto;
  final String? birthdayName;

  final bool issharewithphoto;

  // New fields to support custom types and animated templates
  final PosterData? posterData;
  final String? postType;
  final Map<String, dynamic>? coordinates;
  final String? backgroundUrl;
  final String? mediaType;

  const PremiumView({
    super.key,
    required this.imageUrl,
    required this.isPoster,
    this.isBirthday,
    this.birthdayName,
    this.birthdayPhoto,
    this.isTestUser = false,
    this.issharewithphoto = true,
    this.posterData,
    this.postType,
    this.coordinates,
    this.backgroundUrl,
    this.mediaType,
  });

  @override
  State<PremiumView> createState() => _PremiumViewState();
}

class _PremiumViewState extends State<PremiumView> {
  final TemplatesViewModel viewm = TemplatesViewModel();

  @override
  void initState() {
    super.initState();
    viewm.initialize();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    return ViewModelBuilder<PremiumViewModel>.reactive(
        viewModelBuilder: () => PremiumViewModel(),
        onModelReady: (viewModel) async =>
            await viewModel.fetchSubscriptionDetails(),
        builder: (context, viewModel, child) => SafeArea(
                child: Scaffold(
              backgroundColor: Colors.white,
              body: ListView(
                children: [
                  shareImage(viewModel),
                  amountCards(viewModel),
                ],
              ),
              bottomNavigationBar: InkWell(
                  onTap: () {
                    AutoRouter.of(context).push(UPIViewRoute(
                        amount: viewModel.previouspurchased == false
                            ? viewModel.freeTrailValue
                            : viewModel.isAnnualSelected
                                ? viewModel.plan2AfterTax
                                : viewModel.plan1AfterTax,
                        apiKey: viewModel.apiKey,
                        duration: viewModel.isAnnualSelected
                            ? viewModel.plan2label
                            : viewModel.plan1label,
                        packageId: viewModel.previouspurchased == false
                            ? viewModel.plan1PlanId
                            : viewModel.isAnnualSelected
                                ? viewModel.plan2PlanId
                                : viewModel.plan1PlanId));
                  },
                  child: bottomNavigationBar(viewModel)),
            )));
  }

  Widget _getWidgetForMediaType(
    PremiumViewModel premiumViewModel,
    BuildContext context,
    bool isNetworkImage,
    String imageUrl,
  ) {
    final String? rawMediaType = widget.posterData?.mediaType ?? widget.mediaType ?? (widget.isPoster ? 'IMAGE' : 'VIDEO');
    final mediaType = MediaTypeExtension.fromString(rawMediaType);
    final postType = widget.posterData?.postType ?? widget.postType ?? '';

    if (mediaType == MediaType.video) {
      if (postType == "ANIMATED") {
        return AnimatedVideoItem(
          posterData: widget.posterData ?? PosterData(
            postid: '',
            url: imageUrl,
            mediaType: 'VIDEO',
            postType: 'ANIMATED',
          ),
          premiumStatus: false,
          viewModel: viewm,
          isEditable: false,
        );
      } else {
        return Template_video(
          imageUrl: imageUrl,
          premiumStatus: false,
          showCTA: false,
          isPoster: false,
          selectedCategoryId: "",
          isHttp: isNetworkImage,
          showLeaderPhotos: true,
          isHOme: true,
          isBottomsheet: true,
          viewModel: viewm,
          posterData: widget.posterData,
          postType: postType,
          coordinates: widget.posterData?.coordinates ?? widget.coordinates,
          backgroundUrl: widget.posterData?.backgroundUrl ?? widget.backgroundUrl,
          onImageAdded: () {
            setState(() {});
          },
        );
      }
    } else {
      if (postType == "CUSTOM" || postType == "FRAME") {
        return Template_right_1(
          imageUrl: imageUrl,
          premiumStatus: false,
          showCTA: false,
          isPoster: true,
          selectedCategoryId: "",
          isHttp: isNetworkImage,
          showLeaderPhotos: true,
          isHOme: true,
          isBottomsheet: true,
          viewModel: viewm,
          posterData: widget.posterData,
          postType: postType,
          coordinates: widget.posterData?.coordinates ?? widget.coordinates,
          backgroundUrl: widget.posterData?.backgroundUrl ?? widget.backgroundUrl,
          onImageAdded: () {
            setState(() {});
          },
        );
      } else {
        return Template_right_1(
          selectedCategoryId: "",
          imageUrl: widget.imageUrl,
          showCTA: false,
          premiumStatus: false,
          isHttp: isNetworkImage,
          isPoster: true,
          isHOme: true,
          isBirthdayShare: true,
          isBirthDay: widget.isBirthday,
          birthdayName: widget.birthdayName,
          birthdayPhoto: widget.birthdayPhoto,
        );
      }
    }
  }

  Widget shareImage(PremiumViewModel viewModel) {
    String imageUrlOrPath = widget.imageUrl;
    bool isNetworkImage = imageUrlOrPath.startsWith('https://');
    return FutureBuilder(
      future: userImage(viewModel),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.data != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18),
                child: _getWidgetForMediaType(
                  viewModel,
                  context,
                  isNetworkImage,
                  widget.imageUrl,
                ),
              ),
            ],
          );
        } else {
          return CircularProgressIndicator();
        }
      },
    );
  }

  Widget amountCards(PremiumViewModel viewModel) {
    return viewModel.previouspurchased == true
        ? Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 2),
                child: Text(
                  viewModel.subTitleText,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    fontSize: 28,
                    fontFamily: 'Mukta',
                    color: Colors.black87.withAlpha(200),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 21),
                child: GestureDetector(
                  onTap: () async {
                    viewModel.isAnnualSelected = false;
                  },
                  child: viewModel.previouspurchased == false
                      ? PurchasePlans(
                          additionalPlanText: viewModel.additionalPlanTextplan1,
                          planAmount: viewModel.freeTrailValue,
                          gstPercentage: 18,
                          isSelected: viewModel.isAnnualSelected ? false : true,
                          planDuration: viewModel.plan1label,
                          sublabel: viewModel.plan1PlanText,
                          strikeprice: '',
                          discountText: viewModel.plan1Discount,
                          showDiscount:
                              viewModel.plan1Discount == '' ? false : true,
                          planId: viewModel.plan1PlanId,
                        )
                      : PurchasePlans(
                          additionalPlanText: viewModel.additionalPlanTextplan1,
                          planAmount: viewModel.plan1AfterTax,
                          gstPercentage: 18,
                          isSelected: viewModel.isAnnualSelected ? false : true,
                          planDuration: viewModel.plan1label,
                          sublabel: viewModel.plan1PlanText,
                          strikeprice: viewModel.plan1Strike != 0 ? viewModel.plan1Strike.toString() : '',
                          discountText: viewModel.plan1Discount,
                          showDiscount:
                              viewModel.plan1Discount == '' ? false : true,
                          planId: viewModel.plan2PlanId,
                        ),
                ),
              ),
              viewModel.plan1Discount == ''
                  ? SizedBox(
                      height: 8,
                    )
                  : const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () {
                    viewModel.isAnnualSelected = true;
                  },
                  child: PurchasePlans(
                    additionalPlanText: viewModel.additionalPlanTexplan2,
                    sublabel: viewModel.plan2PlanText,
                    planDuration: viewModel.plan2label,
                    planAmount: viewModel.plan2AfterTax,
                    gstPercentage: 18,
                    discountText: viewModel.plan2Discount,
                    strikeprice: viewModel.plan2Strike.toString(),
                    isSelected: viewModel.isAnnualSelected ? true : false,
                    showDiscount: viewModel.plan2Discount == '' ? false : true,
                    planId: viewModel.plan2PlanId,
                  ),
                ),
              ),
              SizedBox(
                height: 30,
              ),
            ],
          )
        : Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  child: TrailPurchaseWidgetWithoutCardPlans(
                    planText: viewModel.plan1PlanTitleText,
                    subtitle: viewModel.plan1PlanText,
                    traildays: viewModel.freeTrailValue,
                    planAmount: viewModel.plan1AfterTax,
                    gstPercentage: 18,
                    isSelected: true,
                    planDuration: '/month',
                    trailValue: viewModel.previouspurchased,
                    trailprice: viewModel.freeTrailValue,
                    showDiscount: true,
                    planId: viewModel.plan1PlanId,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          );
  }

  Widget bottomNavigationBar(PremiumViewModel viewModel) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.125,
      child: Column(
        children: [
          viewModel.previouspurchased == true
              ? GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => TERMSDocument()));
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        viewModel.renewalText,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          fontFamily: 'Mukta',
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        viewModel.tncText,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          fontFamily: 'Mukta',
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => TERMSDocument()));
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        viewModel.additionalPlanTextplan1 == ''
                            ? SizedBox()
                            : Text(
                                viewModel.additionalPlanTextplan1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  fontFamily: 'Mukta',
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                        SizedBox(
                          width: 2,
                        ),
                        // Text(
                        //   viewModel.renewalText,
                        //   style: const TextStyle(
                        //     fontWeight: FontWeight.w400,
                        //     fontSize: 16,
                        //     fontFamily: 'Mukta',
                        //     color: Colors.grey,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                        Text(
                          viewModel.tncText,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            fontFamily: 'Mukta',
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
          SizedBox(
            height: 6,
          ),
          Container(
            padding:
                const EdgeInsets.only(left: 16, right: 16, bottom: 6, top: 4),
            margin: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
            decoration: BoxDecoration(
                color: const Color(0xff0285FB),
                borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Purchase ',
                  style: TextStyle(
                    fontSize: 28,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  viewModel.previouspurchased == false
                      ? "₹${viewModel.freeTrailValue} "
                      : viewModel.isAnnualSelected
                          ? "₹${viewModel.plan2AfterTax}"
                          : "₹${viewModel.plan1AfterTax}",
                  style: const TextStyle(
                      fontSize: 32,
                      fontFamily: 'Work-Sans',
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<Widget> userImage(PremiumViewModel viewModel) async {
    int? selectedID = viewModel.prefs.getInt('SelectedID');

    if (selectedID != null) {
      try {
        var userImage = await UserImage().returnSelectedUserImage(selectedID);
        return Image.file(userImage,
            fit: BoxFit.contain,
            width: 260,
            height: 260,
            alignment: Alignment.bottomCenter);
      } catch (e) {
        return Container(
            child: const Icon(LucideIcons.image, size: 64, color: Colors.grey));
      }
    } else {
      return Container(
          child: const Icon(LucideIcons.image, size: 64, color: Colors.grey));
    }
  }
}
