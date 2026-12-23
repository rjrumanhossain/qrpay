part of '../cardyfie_details_screen.dart';

class AddressWidgetCardyfie extends StatelessWidget {
  AddressWidgetCardyfie({super.key});
  final controller = Get.put(CardyfieDetailsController());
  @override
  Widget build(BuildContext context) {
    var myCards = controller.cardDetailsModelCardyfie.data.myCard;
    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.paddingSize * 0.8,
              bottom: Dimensions.paddingSize * 0.4,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: TitleHeading3Widget(
              text: Strings.address,
              textAlign: TextAlign.left,
              fontWeight: FontWeight.w700,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            ),
          ),
          Divider(
            thickness: 1,
            height: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor.withValues(alpha: 0.7),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.paddingSize * 0.5,
              bottom: Dimensions.paddingSize * 0.7,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                TitleHeading4Widget(
                  text: Strings.billingAddress,
                  fontWeight: FontWeight.w400,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor
                            .withValues(alpha: 0.6)
                      : CustomColor.primaryLightTextColor
                            .withValues(alpha: 0.55),
                ),
                verticalSpace(Dimensions.heightSize * 0.5),
                TitleHeading5Widget(
                  text: myCards.address,
                  fontWeight: FontWeight.w600,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor
                      : CustomColor.primaryTextColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
