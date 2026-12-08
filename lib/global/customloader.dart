import 'package:bjpnew/widgets/status_animation_widget.dart';
 import 'package:flutter/material.dart';

class CustomLoader extends StatelessWidget {
  final String message;
  final String? processingStep;

  CustomLoader({required this.message, this.processingStep});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Full-screen semi-transparent overlay
        Positioned.fill(
          child: Container(
            color: Colors.black.withAlpha(200),
          ),
        ),

        // Centered dialog box
        Positioned.fill(
          child: Center(
            child: Material(
              elevation: 24, // High elevation to ensure it's on top
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: EdgeInsets.all(24),
                width: MediaQuery.of(context).size.width * 0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // "Please wait" text at the top
                    // Text(
                    //   "Please wait",
                    //   textAlign: TextAlign.center,
                    //   style: TextStyle(
                    //     fontSize: 22,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.black87,
                    //   ),
                    // ),
                    // SizedBox(height: 16),

                    // "Video is processing" text in the middle
                    Text(
                      "Video is processing",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 16),
                    if (processingStep != null && processingStep!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          processingStep!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
               const AppStatusIcon.processing(size: 48),
     
                    // Processing step text (if available)
                    

                    // Circular progress indicator at the bottom
                    // Container(
                    //   width: 60,
                    //   height: 60,
                    //   decoration: BoxDecoration(
                    //     color: Colors.blue.withAlpha(30),
                    //     shape: BoxShape.circle,
                    //   ),
                    //   child: Center(
                    //     child: CircularProgressIndicator(
                    //       valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    //       strokeWidth: 4,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
