import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/custom_style.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading3_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';

import '../../language/language_controller.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';

class TransactionWidget extends StatelessWidget {
  const TransactionWidget(
      {super.key,
      required this.amount,
      this.payable = '',
      required this.title,
      required this.dateText,
      this.status,
      required this.transaction,
      required this.monthText,
      this.onTap});

  final String title, monthText, dateText, amount, payable, transaction;
  final String? status;

  /// Optional tap action (e.g. open transaction details). Null keeps the row
  /// inert, preserving existing behaviour everywhere else.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = Get.isDarkMode;
    final Color mutedColor = dark
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.55)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);
    final Color titleColor =
        dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;
    // Wise-style row: borderless, breathable — circular date avatar,
    // bold title over muted reference, right-aligned amounts, and a
    // hairline divider instead of a boxed card.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radius),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.heightSize * 0.85,
        ),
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
            // Circular date avatar (soft-green like the dashboard chips).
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
                        ? CustomColor.primaryDarkTextColor
                            .withValues(alpha: 0.6)
                        : CustomColor.primaryLightColor
                            .withValues(alpha: 0.75),
                  ),
                ],
              ),
            ),
            horizontalSpace(Dimensions.widthSize * 1.2),
            // Title + reference.
            Expanded(
              child: Column(
                crossAxisAlignment: crossStart,
                mainAxisAlignment: mainCenter,
                children: [
                  Row(
                    crossAxisAlignment: crossCenter,
                    children: [
                      Flexible(
                        child: TitleHeading3Widget(
                          text: Get.find<LanguageController>().getTranslation(
                            snakeCaseToCamelCase(title),
                          ),
                          fontSize: Dimensions.headingTextSize4,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                          maxLines: 1,
                          textOverflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Visibility(
                        visible: status != null,
                        child: Container(
                          margin: EdgeInsets.only(
                            left: Dimensions.marginSizeHorizontal * 0.25,
                          ),
                          width: Dimensions.widthSize * 0.75,
                          height: Dimensions.widthSize * 0.75,
                          decoration: BoxDecoration(
                            color: status == 'Pending'
                                ? CustomColor.pendingColor
                                : status == 'success'
                                    ? CustomColor.successColor
                                    : CustomColor.redColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpace(Dimensions.heightSize * 0.3),
                  CustomTitleHeadingWidget(
                    text: transaction,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                    style: CustomStyle.darkHeading4TextStyle.copyWith(
                      fontSize: Dimensions.headingTextSize5,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpace(Dimensions.widthSize * 0.8),
            // Amounts — primary bold, converted value muted.
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TitleHeading3Widget(
                  text: amount,
                  fontSize: Dimensions.headingTextSize4,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                  maxLines: 1,
                ),
                if (payable != '') ...[
                  verticalSpace(Dimensions.heightSize * 0.3),
                  TitleHeading3Widget(
                    text: payable,
                    fontSize: Dimensions.headingTextSize5,
                    fontWeight: FontWeight.w500,
                    color: mutedColor,
                    maxLines: 1,
                  ),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  String snakeCaseToCamelCase(String input) {
    List<String> parts = input.split('-');
    String camelCase = parts.first.toLowerCase() +
        parts
            .sublist(1)
            .map((part) =>
                part[0].toUpperCase() + part.substring(1).toLowerCase())
            .join();
    return camelCase;
  }
}
