import '../../../../../../utils/basic_screen_imports.dart';
import '../../../../../../widgets/text_labels/title_heading5_widget.dart';

class TransactionWidget extends StatelessWidget {
  const TransactionWidget({
    super.key,
    required this.amount,
    required this.title,
    required this.dateText,
    required this.transaction,
    required this.monthText,
  });

  final String title, monthText, dateText, amount, transaction;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final Color mutedColor = Get.isDarkMode
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);
    final Color valueColor = Get.isDarkMode
        ? CustomColor.primaryDarkTextColor
        : CustomColor.primaryTextColor;

    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.paddingSize * 0.5),
      child: Container(
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? CustomColor.primaryBGDarkColor
              : CustomColor.whiteColor,
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          border: Border.all(
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
        ),
        padding: EdgeInsets.all(Dimensions.paddingSize * 0.5),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Container(
                margin: EdgeInsets.only(
                  top: Dimensions.marginSizeVertical * 0.4,
                  bottom: Dimensions.marginSizeVertical * 0.4,
                  right: Dimensions.marginSizeVertical * 0.2,
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSize * 0.4,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.08)
                      : CustomColor.kDarkBlue,
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                ),
                child: Column(
                  mainAxisAlignment: mainCenter,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: crossCenter,
                  children: [
                    TitleHeading4Widget(
                      text: dateText,
                      fontSize: screenWidth >= 600
                          ? Dimensions.headingTextSize3
                          : Dimensions.headingTextSize3 * 1.6,
                      fontWeight: FontWeight.w800,
                      color: Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor,
                    ),
                    TitleHeading5Widget(
                      text: monthText,
                      fontWeight: FontWeight.w500,
                      color: Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor,
                    ),
                  ],
                ),
              ),
            ),
            horizontalSpace(Dimensions.marginSizeHorizontal * 0.4),
            Expanded(
              flex: 8,
              child: Column(
                crossAxisAlignment: crossStart,
                mainAxisAlignment: mainCenter,
                children: [
                  TitleHeading3Widget(
                    text: title,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.w700,
                    fontSize: screenWidth >= 600
                        ? Dimensions.headingTextSize6
                        : Dimensions.headingTextSize4 + 1,
                    color: valueColor,
                  ),
                  verticalSpace(Dimensions.widthSize * 0.5),
                  CustomTitleHeadingWidget(
                    text: transaction,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                    style: CustomStyle.darkHeading5TextStyle.copyWith(
                      fontSize: Dimensions.headingTextSize5,
                      fontWeight: FontWeight.w400,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpace(Dimensions.widthSize),
            Expanded(
              flex: 3,
              child: TitleHeading4Widget(
                text: amount,
                textAlign: TextAlign.right,
                fontWeight: FontWeight.w700,
                color: valueColor,
                fontSize: screenWidth >= 600
                    ? Dimensions.headingTextSize6
                    : Dimensions.headingTextSize5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
