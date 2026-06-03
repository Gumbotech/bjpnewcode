import 'package:auto_route/auto_route.dart';
import 'package:bjpnew/screens/bottombar.dart/bottombar.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_viewmodel.dart';

@RoutePage()
class SelectPartyView extends StatefulWidget {
  const SelectPartyView({Key? key}) : super(key: key);

  @override
  State<SelectPartyView> createState() => _SelectPartyViewState();
}

class _SelectPartyViewState extends State<SelectPartyView> {
  Future<Map<String, dynamic>> _loadData(OnboardingDetailsViewModel viewModel) async {
    final prefs = await SharedPreferences.getInstance();
    final state = prefs.getString('CategorySelected') ?? '';
    final parties = await viewModel.getSelectedStateParties();
    return {
      'state': state,
      'parties': parties,
    };
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    return ViewModelBuilder<OnboardingDetailsViewModel>.reactive(
      viewModelBuilder: () => OnboardingDetailsViewModel(),
      builder: (context, viewModel, child) => Scaffold(
        backgroundColor: themeData.colorScheme.background,
        body: FutureBuilder<Map<String, dynamic>>(
          future: _loadData(viewModel),
          builder: (BuildContext context, AsyncSnapshot<Map<String, dynamic>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  color: Colors.black54,
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            } else {
              final String state = snapshot.data?['state'] ?? '';
              final List<Map<String, String>> parties =
                  snapshot.data?['parties'] ?? [];

              if (parties.isEmpty) {
                return Center(
                  child: Text(
                    'No parties found for $state',
                    style: TextStyle(
                      fontFamily: 'Work-Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }

              // Format state name for UI (e.g. UTTAR_PRADESH -> Uttar Pradesh)
              final formattedState = state
                  .split('_')
                  .map((str) => str.isNotEmpty
                      ? '${str[0].toUpperCase()}${str.substring(1).toLowerCase()}'
                      : '')
                  .join(' ');

              return Column(
                children: [
                  const SizedBox(height: 64),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Center(
                      child: Text(
                        'Select Your Party in $formattedState',
                        style: TextStyle(
                          fontSize: 24,
                          fontFamily: 'Mukta',
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // Number of columns
                          crossAxisSpacing: 16, // Horizontal spacing
                          mainAxisSpacing: 16, // Vertical spacing
                          childAspectRatio: 1.1, // Aspect ratio for each item
                        ),
                        itemCount: parties.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Map<String, String> stateInfo = parties[index];
                          final String partyId = stateInfo['partyId'] ?? '';
                          final String partyName = stateInfo['partyName'] ?? partyId;
                          final String logo = stateInfo['partyLogo'] ?? '';

                          return GestureDetector(
                            onTap: () async {
                              await _savePartySelection(partyId, logo);
                              await viewModel.setParty(partyId, logo);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$partyName selected successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => MyBottomBarView(),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: themeData.colorScheme.shadow.withAlpha(30),
                                    blurRadius: 12,
                                  )
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (logo.isNotEmpty)
                                    logo.startsWith('http')
                                        ? Image.network(
                                            logo,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.contain,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.broken_image,
                                                size: 80,
                                                color: Colors.grey,
                                              );
                                            },
                                          )
                                        : Image.asset(
                                            logo,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.contain,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.broken_image,
                                                size: 80,
                                                color: Colors.grey,
                                              );
                                            },
                                          )
                                  else
                                    const Icon(
                                      Icons.image,
                                      size: 80,
                                      color: Colors.grey,
                                    ),
                                  const SizedBox(height: 8),
                                  Text(
                                    partyName,
                                    style: TextStyle(
                                      fontFamily: 'Work-Sans',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: themeData.colorScheme.onSurface,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _savePartySelection(String party, String logo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedParty', party);
    await prefs.setString('selectedPartyLogo', logo);
  }
}
