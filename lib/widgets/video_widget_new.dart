import 'package:flutter/material.dart';
import 'package:bjpnew/screens/premium-screen-mvvm/phonepe_premiumview.dart';
import 'package:bjpnew/screens/template/poster_dynamic_video/video/smart_video_player.dart';

class TemplateVideoNew extends StatelessWidget {
  final String videoUrl;
  final bool premiumStatus;
  final String postId;

  const TemplateVideoNew({
    Key? key,
    required this.videoUrl,
    required this.premiumStatus,
    required this.postId,
  }) : super(key: key);

  void _showPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.lock_outline, color: Colors.orange),
              SizedBox(width: 10),
              Text("Premium Required",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ],
          ),
          content: const Text(
              "You can watch this video, but sharing and downloading features require a premium subscription."),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PremiumView(
                      issharewithphoto: true,
                      imageUrl: videoUrl,
                      isPoster: !(videoUrl.startsWith('https://video') ||
                          videoUrl.toLowerCase().endsWith('.mp4')),
                      isTestUser: false,
                      isBirthday: false,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                backgroundColor: Colors.orange,
              ),
              icon: const Icon(Icons.star, color: Colors.white),
              label: const Text("Upgrade to Premium",
                  style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.grey[700])),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // The main player
        SmartVideoPlayer(
          key: ValueKey(postId),
          videoUrl: videoUrl,
          width: screenWidth,
        ),

        // Lock icon for non-premium users
        if (!premiumStatus)
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () => _showPurchaseDialog(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock,
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
