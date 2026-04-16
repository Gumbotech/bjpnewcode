import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bjpnew/utils/Singletons/prefs_singleton.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stacked/stacked.dart';

import 'package:bjpnew/const/platformsdetails.dart';

class PremiumViewModel extends BaseViewModel {
  bool _isAnnualSelected = true;
  bool get isAnnualSelected => _isAnnualSelected;
  late String selectedPackageId;

  void selectPackage(String packageId) {
    selectedPackageId = packageId;
  }

  final Prefs _prefs = Prefs.instance;

  Prefs get prefs => _prefs;
  bool get premiumStatus => _prefs.getBool('isPremium') ?? false;
  set isAnnualSelected(bool value) {
    _isAnnualSelected = value;
    notifyListeners();
  }

  bool _previouspurchased = false;
  bool get previouspurchased => _previouspurchased;

  int _freeTrailValue = 0;
  int get freeTrailValue => _freeTrailValue;

  bool _premiumUser = false;
  bool get premiumUser => _premiumUser;

  String _apiKey = '';
  String get apiKey => _apiKey;

  String _subTitleText = 'Share Unlimited Posters with Your Photo';
  String get subTitleText => _subTitleText;

  String _renewalText = 'Auto Renewal';
  String get renewalText => _renewalText;

  String _tncText = ' T&C Apply';
  String get tncText => _tncText;

  String _getdesignflag = 'DESIGN_1';
  String get getdesignflag => _getdesignflag;

  int _premiumTill = 0;
  int get premiumTill => _premiumTill;

  int _plan1Amount = 0;
  int get plan1Amount => _plan1Amount;

  int _plan1AfterTax = 0;
  int get plan1AfterTax => _plan1AfterTax;

  String _plan1PlanId = '';
  String get plan1PlanId => _plan1PlanId;

  int _plan1Strike = 0;
  int get plan1Strike => _plan1Strike;

  String _plan1PlanText = '';
  String get plan1PlanText => _plan1PlanText;
  String _plan1PlanTitleText = '';
  String get plan1PlanTitleText => _plan1PlanTitleText;

  String _plan1Discount = '';
  String get plan1Discount => _plan1Discount;

  String _additionalPlanTextplan1 = '';
  String get additionalPlanTextplan1 => _additionalPlanTextplan1;

  String _plan1label = '';
  String get plan1label => _plan1label;

  int _plan2Amount = 0;
  int get plan2Amount => _plan2Amount;

  int _plan2AfterTax = 0;
  int get plan2AfterTax => _plan2AfterTax;

  String _plan2PlanId = '';
  String get plan2PlanId => _plan2PlanId;

  int _plan2Strike = 0;
  int get plan2Strike => _plan2Strike;

  String _plan2PlanText = '';
  String get plan2PlanText => _plan2PlanText;

  String _plan2PlanTitleText = '';
  String get plan2PlanTitleText => _plan2PlanTitleText;

  String _plan2Discount = '';
  String get plan2Discount => _plan2Discount;

  String _additionalPlanTextplan2 = '';
  String get additionalPlanTexplan2 => _additionalPlanTextplan2;

  String _plan2label = '';
  String get plan2label => _plan2label;

  String _englishprivacytnc =
      'For the first month, enjoy our service at an introductory charge of just ₹5. From the second month onwards, the subscription will be charged at ₹99 per month.';
  String get englishprivacytnc => _englishprivacytnc;

  String _hindiprivacytnc =
      'पहले महीने के लिए, केवल ₹5 के प्रारंभिक शुल्क पर हमारी सेवा का आनंद लें। दूसरे महीने से, सदस्यता के लिए ₹99 प्रति माह शुल्क लिया जाएगा।';
  String get hindiprivacytnc => _hindiprivacytnc;

  Future<void> fetchSubscriptionDetails() async {
    final url = Uri.parse(
        'https://backend.designboxconsuting.com/poster/subscription/v1/subscriptions');

    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    final String? userId = prefs.getString('userId');
    final String? deviceId = prefs.getString('deviceId');

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'TOKEN': token ?? "",
      'app-user-id': userId ?? "",
      "DEVICE-ID": deviceId ?? '',
      "CLIENT-VERSION": AppInfoService.clientVersion,
      "CLIENT-TYPE": "ANDROID",
      "CLIENT-VERSION-CODE": AppInfoService.clientVersionCode,
      "package-name": AppInfoService.packageName
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final String decodedBody = utf8.decode(response.bodyBytes);

        final jsonData = jsonDecode(decodedBody);
        // final jsonData = jsonDecode(response.body);
        final List<dynamic> list = jsonData['subscriptionList'];

        if (list.isEmpty) {
          return;
        }

        final plan1 = list[0];
        _plan1Amount = plan1['price'] ?? 0;
        _plan1AfterTax = plan1['priceAfterTax'] ?? 0;
        _plan1PlanId = plan1['packageId'] ?? '';
        _plan1Strike = plan1['strikePrice'] ?? 0;
        _plan1PlanText = plan1['planText'] ?? "";
        _plan1PlanTitleText = plan1['planTitleText'] ?? "";
        _plan1Discount = plan1['discountText'] ?? "";
        _plan1label = plan1['label'] ?? "1 month";
        _additionalPlanTextplan1 = plan1['additionalPlanText'] ?? "";

        if (list.length > 1) {
          final plan2 = list[1];
          _plan2Amount = plan2['price'] ?? 0;
          _plan2AfterTax = plan2['priceAfterTax'] ?? 0;
          _plan2PlanId = plan2['packageId'] ?? '';
          _plan2Strike = plan2['strikePrice'] ?? 0;
          _plan2PlanText = plan2['planText'] ?? "";
          _plan2PlanTitleText = plan2['planTitleText'] ?? "";
          _plan2Discount = plan2['discountText'] ?? "";
          _plan2label = plan2['label'] ?? "1 year";
          _additionalPlanTextplan2 = plan2['additionalPlanText'] ?? "";
        }

        _subTitleText = _plan1PlanTitleText.isNotEmpty == true
            ? _plan1PlanTitleText
            : _plan2PlanTitleText.isNotEmpty == true
                ? _plan2PlanTitleText
                : _subTitleText;

        _renewalText = _additionalPlanTextplan1.isNotEmpty == true
            ? _additionalPlanTextplan1
            : _additionalPlanTextplan2.isNotEmpty == true
                ? _additionalPlanTextplan2
                : _renewalText;

        _freeTrailValue = getTrialPrice(list);

        _premiumUser = jsonData['premiumUser'] ?? false;
        _premiumTill = jsonData['premiumTill'] ?? 0;
        bool firstPurchase = jsonData['firstPurchase'] ?? false;
        _previouspurchased = !firstPurchase;
        _apiKey = jsonData['apiKey'] ?? jsonData['rzpApiKey'] ?? '';

        notifyListeners();
      } else {
        print('Failed to fetch subscription details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching subscription details: $e');
    }
  }

  int getTrialPrice(List<dynamic> list) {
    try {
      final planWithTrial = list.firstWhere(
        (p) {
          final raw = p['trialPrice'];
          if (raw == null) return false;
          final price = int.tryParse(raw.toString()) ?? 0;
          return price > 0;
        },
        orElse: () => null,
      );
      if (planWithTrial == null) return 0;
      return int.parse(planWithTrial['trialPrice'].toString());
    } catch (e) {
      print("Error getting trial price: $e");
      return 0;
    }
  }

  int get monthlyAmount => _plan1Amount;
  int get annualAmount => _plan2Amount;
  String get monthPlanId => _plan1PlanId;
  String get yearlyPlanId => _plan2PlanId;
  int get priceAfterTaxAnnual => _plan2AfterTax;
  int get priceAfterTax => _plan1AfterTax;
}
