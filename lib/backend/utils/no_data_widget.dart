import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';

import '../../language/strings.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';

/// Wise-style empty state: soft-green circular chip + muted label.
/// Dark-mode aware — used by every empty log/list screen.
class NoDataWidget extends StatelessWidget {
  const NoDataWidget({super.key, this.title});
  final String? title;

  @override
  Widget build(BuildContext context) {
    final bool dark = Get.isDarkMode;
    final Color mutedColor = dark
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.55)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);
    return Align(
      alignment: Alignment.center,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSize),
        margin: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: Dimensions.iconSizeLarge * 2.6,
                height: Dimensions.iconSizeLarge * 2.6,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dark
                      ? CustomColor.whiteColor.withValues(alpha: 0.06)
                      : CustomColor.kDarkBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: dark
                      ? CustomColor.brightGreenColor
                      : CustomColor.primaryLightColor,
                  size: Dimensions.iconSizeLarge * 1.2,
                ),
              ),
              verticalSpace(Dimensions.heightSize * 0.9),
              TitleHeading4Widget(
                text: title ?? Strings.emptyStatus,
                color: mutedColor,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w600,
              )
            ],
          ),
        ),
      ),
    );
  }
}
