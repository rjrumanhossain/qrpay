import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../text_labels/title_heading4_widget.dart';

extension AmountInformation on Widget {
  /// Wise-style amount breakdown card: muted labels, bold values,
  /// emphasized total. Dark-mode aware.
  Widget amountInformationWidget({
    required information,
    required enterAmount,
    required enterAmountRow,
    required fee,
    required feeRow,
    received,
    receivedRow,
    total,
    totalRow,
  }) {
    final bool dark = Get.isDarkMode;
    final Color cardColor =
        dark ? CustomColor.whiteColor.withValues(alpha: 0.05) : CustomColor.whiteColor;
    final Color borderColor = dark
        ? CustomColor.whiteColor.withValues(alpha: 0.1)
        : CustomColor.borderLightColor;
    final Color headingColor =
        dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;
    final Color mutedColor = dark
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);
    final Color accentColor =
        dark ? CustomColor.brightGreenColor : CustomColor.primaryLightColor;

    Widget row(String label, String value, {bool emphasized = false}) {
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.heightSize * 0.55),
        child: Row(
          mainAxisAlignment: mainSpaceBet,
          children: [
            TitleHeading4Widget(
              text: label,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              color: emphasized ? accentColor : mutedColor,
            ),
            TitleHeading4Widget(
              text: value,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
              color: emphasized ? accentColor : headingColor,
            ),
          ],
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize * 0.4),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.marginSizeVertical * 0.6,
              bottom: Dimensions.marginSizeVertical * 0.4,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: TitleHeading4Widget(
              text: information,
              fontWeight: FontWeight.w700,
              color: headingColor,
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: borderColor.withValues(alpha: 0.6),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.marginSizeVertical * 0.1,
              bottom: Dimensions.marginSizeVertical * 0.6,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: Column(
              children: [
                row(enterAmount, enterAmountRow),
                row(fee, feeRow),
                if (received != null) row(received, receivedRow ?? ''),
                if (total != null)
                  row(total, totalRow ?? '', emphasized: true),
              ],
            ),
          )
        ],
      ),
    );
  }
}
