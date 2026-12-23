part of "../cardyfie_create_card_screen.dart";

class CardyfiePendingWidget extends StatelessWidget {
  const CardyfiePendingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize),
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.9),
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
          Row(
            crossAxisAlignment: crossCenter,
            children: [
              // Icon Circle
              Container(
                padding: EdgeInsets.all(Dimensions.paddingSize * 0.3),
                decoration: BoxDecoration(
                  color: CustomColor.pendingColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info,
                  size: 20,
                  color: CustomColor.pendingColor,
                ),
              ),
              horizontalSpace(Dimensions.marginSizeHorizontal * 0.5),

              // Status Text
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: Strings.statusOfThe,
                    style: TextStyle(
                      fontSize: Dimensions.headingTextSize5,
                      color: Get.isDarkMode
                          ? CustomColor.primaryDarkTextColor
                          : CustomColor.primaryTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: Strings.pending,
                        style: TextStyle(
                          color: CustomColor.pendingColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          verticalSpace(Dimensions.marginSizeVertical * 0.7),
          Text(
            Strings.pleaseWaitUntill,
            style: TextStyle(
              fontSize: Dimensions.headingTextSize5,
              fontWeight: FontWeight.w500,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.7)
                  : CustomColor.primaryLightTextColor.withValues(alpha: 0.6),
            ),
          ),

          verticalSpace(Dimensions.marginSizeVertical * 0.7),

          Center(
            child: PrimaryButton(
              title: Strings.updateCustomer,
              onPressed: () {
                Get.toNamed(Routes.cardyfieUpdateCustomerScreen);
              },
            ),
          ),
        ],
      ),
    );
  }
}
