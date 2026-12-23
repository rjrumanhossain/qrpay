import 'package:qrpay/utils/basic_screen_imports.dart';

extension PreviewRecipient on Widget {
  /// Wise-style billing card: white surface w/ subtle border, bold header,
  /// muted label / bold value rows. Dark-mode aware.
  Widget billingInfo({
    required recipient,
    required billType,
    required billNumber,
    required billMonth,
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

    Widget row(String label, String value) {
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.heightSize * 0.45),
        child: Row(
          mainAxisAlignment: mainSpaceBet,
          children: [
            TitleHeading4Widget(
              text: label,
              fontWeight: FontWeight.w500,
              color: mutedColor,
            ),
            TitleHeading4Widget(
              text: value,
              fontWeight: FontWeight.w700,
              color: headingColor,
            ),
          ],
        ),
      );
    }

    return Container(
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
              text: recipient,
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
              top: Dimensions.marginSizeVertical * 0.2,
              bottom: Dimensions.marginSizeVertical * 0.6,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: Column(
              children: [
                row(Strings.billType, billType),
                row(Strings.billNumber, billNumber),
                row(Strings.billMonths, billMonth),
              ],
            ),
          )
        ],
      ),
    );
  }
}
