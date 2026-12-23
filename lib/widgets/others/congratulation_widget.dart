import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../language/strings.dart';
import '../../language/language_controller.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';
import '../buttons/primary_button.dart';
import '../text_labels/title_subtitle_widget.dart';

/// Wise-style status dialog: soft circular icon chip (green check on success,
/// red alert on failure), bold title + muted subtitle, neon CTA.
class StatusScreen {
  static void show({
    required BuildContext context,
    required String subTitle,
    required VoidCallback onPressed,
    bool ifSuccess = true,
    bool showAppName = true,
  }) {
    final bool dark = Get.isDarkMode;
    var widget = PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {}
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: Dimensions.marginSizeHorizontal * 0.8,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize,
              vertical: Dimensions.paddingSize * 1.2,
            ),
            decoration: BoxDecoration(
              color: dark
                  ? CustomColor.primaryBGDarkColor
                  : CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(Dimensions.radius * 2.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Distinct success / failure chip (was the same clipart for both).
                Container(
                  width: Dimensions.iconSizeLarge * 3.2,
                  height: Dimensions.iconSizeLarge * 3.2,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ifSuccess
                        ? (dark
                            ? CustomColor.brightGreenColor
                                .withValues(alpha: 0.15)
                            : CustomColor.kDarkBlue)
                        : CustomColor.redColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    ifSuccess
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: ifSuccess
                        ? (dark
                            ? CustomColor.brightGreenColor
                            : CustomColor.primaryLightColor)
                        : CustomColor.redColor,
                    size: Dimensions.iconSizeLarge * 1.8,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 1.2),
                TitleSubTitleWidget(
                  title:
                      ifSuccess ? Strings.congratulations.tr : Strings.opps.tr,
                  subtitle: showAppName
                      ? '${Get.find<LanguageController>().getTranslation(subTitle)} ${Strings.appName}'
                      : subTitle,
                  crossAxisAlignment: crossCenter,
                ),
                verticalSpace(Dimensions.heightSize * 1.8),
                PrimaryButton(
                  title: Strings.okay.tr,
                  onPressed: onPressed,
                )
              ],
            ),
          ),
        ),
      ),
    );

    showDialog(
      context: context,
      builder: (context) {
        return widget;
      },
    );
  }
}
