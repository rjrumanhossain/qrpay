import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'custom_color.dart';
import 'dimensions.dart';

class CustomStyle {
//------------------------dark--------------------------------
  static var darkHeading1TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.whiteColor,
    fontSize: Dimensions.headingTextSize1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.25,
  );
  static var darkHeading2TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.whiteColor,
    fontSize: Dimensions.headingTextSize2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.25,
  );
  static var darkHeading3TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.whiteColor,
    fontSize: Dimensions.headingTextSize3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );
  static var darkHeading4TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.whiteColor.withOpacity(
      0.6,
    ),
    fontSize: Dimensions.headingTextSize4,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );
  static var darkHeading5TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.whiteColor,
    fontSize: Dimensions.headingTextSize5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

//------------------------light--------------------------------
  static var lightHeading1TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryLightTextColor,
    fontSize: Dimensions.headingTextSize1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.25,
  );
  static var lightHeading2TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryLightTextColor,
    fontSize: Dimensions.headingTextSize2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.25,
  );
  static var lightHeading3TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );
  static var lightHeading4TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryLightTextColor,
    fontSize: Dimensions.headingTextSize4,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );
  static var lightHeading5TextStyle = GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryLightTextColor,
    fontSize: Dimensions.headingTextSize5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static var screenGradientBG2 = BoxDecoration(
      gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
        CustomColor.primaryDarkColor,
        CustomColor.primaryBGDarkColor,
      ]));

  static var onboardTitleStyle = GoogleFonts.plusJakartaSans(
      textStyle: TextStyle(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize2,
    fontWeight: FontWeight.w900,
  ));

  static var onboardSubTitleStyle = GoogleFonts.plusJakartaSans(
      textStyle: TextStyle(
    color: CustomColor.primaryTextColor.withValues(alpha: 0.6),
    fontSize: Dimensions.headingTextSize4 * 0.9,
    fontWeight: FontWeight.w400,
  ));

  static var onboardSkipStyle = GoogleFonts.plusJakartaSans(
      textStyle: TextStyle(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize5,
    fontWeight: FontWeight.w500,
  ));
  static var signInInfoTitleStyle = GoogleFonts.plusJakartaSans(
      textStyle: TextStyle(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize2,
    fontWeight: FontWeight.w700,
  ));
  static var signInInfoSubTitleStyle = GoogleFonts.plusJakartaSans(
      textStyle: TextStyle(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize4,
    fontWeight: FontWeight.w400,
  ));
  static var f20w600pri = GoogleFonts.plusJakartaSans(
      textStyle: GoogleFonts.plusJakartaSans(
    color: CustomColor.primaryTextColor,
    fontSize: Dimensions.headingTextSize2,
    fontWeight: FontWeight.w600,
  ));
  static var labelTextStyle = GoogleFonts.plusJakartaSans(
      textStyle: GoogleFonts.plusJakartaSans(
    fontWeight: FontWeight.w600,
    color: CustomColor.primaryLightColor,
    fontSize: Dimensions.headingTextSize4,
  ));

  static var whiteTextStyle = TextStyle(
    color: CustomColor.whiteColor,
    fontSize: Dimensions.headingTextSize3,
    fontWeight: FontWeight.w500,
  );

  static var statusTextStyle = TextStyle(
    fontSize: Dimensions.headingTextSize6,
    fontWeight: FontWeight.w600,
  );

  static var yellowTextStyle = TextStyle(
    color: CustomColor.yellowColor,
    fontSize: Dimensions.headingTextSize6,
    fontWeight: FontWeight.w600,
  );
}
