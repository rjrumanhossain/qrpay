import 'package:qrpay/utils/basic_screen_imports.dart';

extension AmountInformation2 on Widget {
  /// Wise-style fee breakdown card: muted labels, bold values, emphasized
  /// payable total. Dark-mode aware.
  Widget billingInformationWidget({
    required enterAmount,
    required exchangeRate,
    required conversionAmount,
    required totalCharge,
    required totalPayable,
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
              text: Strings.amountInformation,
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
                row(Strings.amount, enterAmount),
                row(Strings.exchangeRate, exchangeRate),
                row(Strings.conversionAmount, conversionAmount),
                row(Strings.totalCharge, totalCharge),
                row(Strings.totalPayable, totalPayable, emphasized: true),
              ],
            ),
          )
        ],
      ),
    );
  }
}
