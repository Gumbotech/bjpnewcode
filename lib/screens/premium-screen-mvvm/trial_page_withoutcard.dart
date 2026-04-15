import 'package:flutter/material.dart';
 
class TrailPurchaseWidgetWithoutCardPlans extends StatelessWidget {
  final String planDuration;
  final int planAmount;
  final bool isSelected;
  final int trailprice;
  final bool trailValue;
  final bool showDiscount;
  final int gstPercentage;
  final String planId;
  final String subtitle;
  final int traildays;
  final String planText;

  TrailPurchaseWidgetWithoutCardPlans({
    Key? key,
    required this.planDuration,
    required this.planAmount,
    required this.traildays,
    required this.subtitle,
    required this.trailValue,
    required this.trailprice,
    required this.isSelected,
    required this.planText,
    this.showDiscount = false,
    required this.gstPercentage,
    required this.planId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                          padding: const EdgeInsets.only(left: 0 , right: 18.75, top: 6.25),
                          child: Stack(
                            children: [
                              Text(
              planText,
              style: TextStyle(
                fontSize: 50,
                fontWeight: FontWeight.w700,
                fontFamily: 'Mukta',
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2.5
                  ..color = Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.grey.withOpacity(0.4),
                    offset: Offset(2.5, 2.5),
                    blurRadius: 5,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
                              ),
                          
                              Text(
                               planText,
              style: TextStyle(
                fontSize: 50,
                fontWeight: FontWeight.w700,
                fontFamily: 'Mukta',
                color: Color(0xff0285FB),
                shadows: [
                  Shadow(
                    color: Colors.grey.withOpacity(0.4),
                    offset: Offset(2.5, 2.5),
                    blurRadius: 5,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ) ,
              
               Stack(
                 children: [
                 Text(
                     "₹${trailprice} ",
                     style: TextStyle(
                       fontSize: 112.5,
                       fontWeight: FontWeight.w700,
                       fontFamily: 'Mukta',
                       foreground: Paint()
                         ..style = PaintingStyle.stroke
                         ..strokeWidth = 2.5
                         ..color = Colors.white,
                       shadows: [
                         Shadow(
                           color: Color(0xff0285FB) ,
                           offset: Offset(0.625, 0.625),
                           blurRadius: 5,
                         ),
                       ],
                     ),
                     textAlign: TextAlign.center,
                   ),
                 ],
               ),
                Text(
                    subtitle,
                     style: TextStyle(
                       fontSize: 27.5,
                       fontWeight: FontWeight.w700,
                       fontFamily: 'Mukta',
                       color: Color(0xff060606 ), // Fill color
                       shadows: [
                         Shadow(
                           color: Colors.grey.withOpacity(0.4),
                           offset: Offset(2.5, 2.5),
                           blurRadius: 5,
                         ),
                       ],
                     ),
                     textAlign: TextAlign.center,
                   ),
             
        ]))]);
          
         
  }
 
}
