part of '../screen/cardyfie_card_screen.dart';

class CategoriesWidget extends StatelessWidget {
  const CategoriesWidget({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final String icon, text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Wise-style action chip: soft green circle with a forest icon and a
    // near-black label (no coloured pill).
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: mainMin,
        children: [
          CircleAvatar(
            radius: screenWidth >= 600 ? 18.r : 20.r,
            backgroundColor: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.kDarkBlue,
            child: CustomImageWidget(
              path: icon,
              height: screenWidth >= 600
                  ? Dimensions.heightSize * 1.1
                  : Dimensions.heightSize * 1.4,
              width: screenWidth >= 600
                  ? Dimensions.widthSize * 1.1
                  : Dimensions.widthSize * 1.4,
              color: Get.isDarkMode
                  ? CustomColor.brightGreenColor
                  : CustomColor.primaryLightColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.5),
          FittedBox(
            child: CustomTitleHeadingWidget(
              text: text,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: CustomStyle.darkHeading5TextStyle.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: Dimensions.headingTextSize6 * 0.95,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor
                    : CustomColor.primaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
