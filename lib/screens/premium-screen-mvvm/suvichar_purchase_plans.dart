import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hexcolor/hexcolor.dart';

class TrailPurchasePlans extends StatelessWidget {
  final String planDuration;
  final int planAmount;
  final bool isSelected;
  final int trailprice;
  final bool trailValue;
  final bool showDiscount;
  final int gstPercentage;
  final String planId;

  TrailPurchasePlans({
    Key? key,
    required this.planDuration,
    required this.planAmount,
    required this.trailValue,
    required this.trailprice,
    required this.isSelected,
    this.showDiscount = false,
    required this.gstPercentage,
    required this.planId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.purple,
              borderRadius: const BorderRadius.all(Radius.circular(18.75)),
              boxShadow: [
                BoxShadow(
                  color: themeData.colorScheme.shadow.withAlpha(30),
                  blurRadius: 15,
                ),
              ],
              border: Border.all(
                width: 2.5,
                color: isSelected
                    ? themeData.colorScheme.primary
                    : Colors.transparent,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Get Unlimited Posters\n     for Just ₹1/Day!",
                        style: TextStyle(
                            fontSize: 35,
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),
                      SizedBox(
                        height: 2.5,
                      ),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'Asset/Icons/TickCircle.svg',
                            height: 32.5,
                            color: Colors.orange,
                          ),
                          SizedBox(
                            width: 12.5,
                          ),
                          Text(
                            "Start trial for Just  ${this.trailprice}rs",
                            style: TextStyle(
                                fontSize: 25,
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w600,
                                color: Colors.black),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 2.5,
                      ),
                      Text(
                        "then 365+ fee and taxes for year - cancel anytime during trial",
                        style: TextStyle(
                            fontSize: 12.5,
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  )
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildDiscountLabel(BuildContext context) {
    ThemeData themeData = Theme.of(context);

    return Container(
      alignment: Alignment.center,
      width: 150,
      height: 37.5,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: themeData.colorScheme.primary,
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Save 95%',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.white, fontSize: 20),
            ),
            TextSpan(
              text: '',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 15, // Adjust the size as needed
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchasePlans extends StatelessWidget {
  final String planDuration;
  final int planAmount;
  final bool isSelected;
  final bool showDiscount;
  final int gstPercentage;
  final String planId;
  final String sublabel;
  final String strikeprice;
  final String discountText;
  final String additionalPlanText;

  PurchasePlans({
    Key? key,
    required this.planDuration,
    required this.additionalPlanText,
    required this.strikeprice,
    required this.planAmount,
    required this.sublabel,
    required this.discountText,
    required this.isSelected,
    this.showDiscount = false,
    required this.gstPercentage,
    required this.planId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: themeData.colorScheme.surface,
            borderRadius: const BorderRadius.all(Radius.circular(18.75)),
            boxShadow: [
              BoxShadow(
                color: themeData.colorScheme.shadow.withAlpha(30),
                blurRadius: 15,
              ),
            ],
            border: Border.all(
              width: 2.5,
              color: isSelected ? Color(0xff0285FB) : Colors.transparent,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                isSelected
                    ? Container(
                        height: 36.25,
                        width: 36.25,
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 21.25,
                          weight: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xff0285FB),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(125)),
                          border: Border.all(
                              width: 1.25, color: HexColor('#0285FB')),
                        ),
                      )
                    : Container(
                        height: 31.25,
                        width: 31.25,
                        decoration: BoxDecoration(
                          borderRadius:
                              const BorderRadius.all(Radius.circular(125)),
                          border: Border.all(width: 1.25, color: Colors.grey),
                        ),
                      ),
                const SizedBox(
                  width: 12.5,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planDuration,
                      style: TextStyle(
                        fontSize: 25,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Color(0xff0285FB) : Colors.black,
                      ),
                    ),
                    Text(
                      sublabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                        color: Color(0xff15242D),
                      ),
                    ),
                  ],
                ),
                Spacer(),
                Text(
                  strikeprice == '' ? '' : "₹${strikeprice}",
                  style: TextStyle(
                    fontSize: 25,
                    color: Color(0xff79878F),
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                SizedBox(
                  width: 6.25,
                ),
                Text(
                  "₹${planAmount.toString()}",
                  style: TextStyle(
                    fontSize: 40,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? Color(0xff0285FB)
                        : themeData.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 60,
          right: 20,
          child: showDiscount
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  child: _buildDiscountLabel(context),
                )
              : const SizedBox(height: 0),
        ),
      ],
    );
  }

  Widget _buildDiscountLabel(BuildContext context) {
    ThemeData themeData = Theme.of(context);

    return Container(
      alignment: Alignment.center,
      // width: 100,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Color(0xff0285FB),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal:14.0),
        child: RichText(
          text: TextSpan(
            children: [
              // TextSpan(
              //   text: ' SAVE ',
              //   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              //         color: Colors.white,
              //         fontSize: 14,
              //       ),
              // ),
              TextSpan(
                text: "${discountText}",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 14, // Adjust the size as needed
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
