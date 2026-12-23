import 'package:qrpay/utils/basic_screen_imports.dart';

extension PreviewAmount on Widget {
  /// Wise-style hero amount block: muted label over an oversized
  /// near-black amount on a soft bordered surface.
  Widget previewAmount({
    required amount,
  }) {
    final bool dark = Get.isDarkMode;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.paddingSize * 1.1,
        horizontal: Dimensions.paddingSize * 0.7,
      ),
      decoration: BoxDecoration(
        color: dark
            ? CustomColor.primaryBGDarkColor
            : CustomColor.primaryLightScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.8),
        border: Border.all(
          color: dark
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      ),
      margin:
          EdgeInsets.symmetric(vertical: Dimensions.marginSizeVertical * 0.2),
      child: Column(
        mainAxisAlignment: mainCenter,
        children: [
          CustomTitleHeadingWidget(
            text: Strings.enteredAmount,
            textAlign: TextAlign.center,
            style: CustomStyle.darkHeading5TextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: dark
                  ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                  : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.4),
          CustomTitleHeadingWidget(
            text: amount,
            textAlign: TextAlign.center,
            style: CustomStyle.darkHeading1TextStyle.copyWith(
              fontSize: Dimensions.headingTextSize1 * 1.35,
              fontWeight: FontWeight.w800,
              color: dark
                  ? CustomColor.whiteColor
                  : CustomColor.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
