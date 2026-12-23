import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/utils/custom_style.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';

import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';

/// Wise-style notification row: circular soft-green date avatar, bold title,
/// muted body, hairline divider (matches the transaction feed rows).
class NotificationWidget extends StatelessWidget {
  const NotificationWidget({
    super.key,
    required this.subtitle,
    required this.title,
    required this.dateText,
    required this.monthText,
  });

  final String title, monthText, dateText, subtitle;

  @override
  Widget build(BuildContext context) {
    final bool dark = Get.isDarkMode;
    final Color mutedColor = dark
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.55)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);
    final Color titleColor =
        dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.7,
      ),
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.85),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 1,
            color: dark
                ? CustomColor.whiteColor.withValues(alpha: 0.06)
                : CustomColor.borderLightColor.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: crossCenter,
        children: [
          // Circular date avatar.
          Container(
            width: Dimensions.iconSizeLarge * 2.1,
            height: Dimensions.iconSizeLarge * 2.1,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark
                  ? CustomColor.whiteColor.withValues(alpha: 0.06)
                  : CustomColor.kDarkBlue,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: mainCenter,
              mainAxisSize: MainAxisSize.min,
              children: [
                TitleHeading4Widget(
                  text: dateText,
                  fontSize: Dimensions.headingTextSize4,
                  fontWeight: FontWeight.w800,
                  color: dark
                      ? CustomColor.primaryDarkTextColor
                      : CustomColor.primaryLightColor,
                ),
                TitleHeading4Widget(
                  text: monthText,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: dark
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                      : CustomColor.primaryLightColor.withValues(alpha: 0.75),
                ),
              ],
            ),
          ),
          horizontalSpace(Dimensions.widthSize * 1.2),
          Expanded(
            child: Column(
              crossAxisAlignment: crossStart,
              mainAxisAlignment: mainCenter,
              children: [
                CustomTitleHeadingWidget(
                  text: title,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                  style: CustomStyle.darkHeading4TextStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 0.3),
                CustomTitleHeadingWidget(
                  text: subtitle,
                  maxLines: 2,
                  textOverflow: TextOverflow.ellipsis,
                  style: CustomStyle.darkHeading5TextStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    color: mutedColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
