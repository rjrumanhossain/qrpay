part of '../cardyfie_details_screen.dart';

class CardyfieDetailsWidget extends StatelessWidget {
  CardyfieDetailsWidget({super.key});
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
              text: Strings.cardInformation,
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
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.7,
              vertical: Dimensions.paddingSize * 0.3,
            ),
            child: Column(
              children: [
                DetailsRowWidget(
                  variable: Strings.cardHolderSName,
                  value: myCards.cardName,
                ),
                DetailsRowWidget(variable: Strings.cardId, value: myCards.ulid),
                DetailsRowWidget(
                  variable: Strings.amount,
                  value: myCards.amount.toString(),
                ),
                DetailsRowWidget(
                  variable: Strings.cardType,
                  value: myCards.cardType,
                ),
                DetailsRowWidget(
                  variable: Strings.cardTier,
                  value: myCards.cardTier,
                ),
                DetailsRowWidget(
                  variable: Strings.customerId,
                  value: myCards.customerUlid,
                ),
                DetailsRowWidget(
                  variable: Strings.cardNumber,
                  value: myCards.realPan,
                ),

                ///>>>>>>>> card cvc
                DetailsRowWidget(variable: Strings.cvc, value: myCards.cvv),

                DetailsRowWidget(
                  variable: Strings.expiration,
                  value: myCards.cardExpTime,
                ),
                DetailsRowWidget(
                  variable: Strings.cardEnvironment,
                  value: myCards.env,
                  showDivider: false,
                ),
                Divider(
                  height: 1,
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.08)
                      : CustomColor.borderLightColor.withValues(alpha: 0.7),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: Dimensions.heightSize * 0.4,
                  ),
                  child: Row(
                    mainAxisAlignment: mainSpaceBet,
                    children: [
                      CustomTitleHeadingWidget(
                        text: Strings.freezeCard,
                        style: CustomStyle.darkHeading4TextStyle.copyWith(
                          color: Get.isDarkMode
                              ? CustomColor.primaryDarkTextColor
                                    .withValues(alpha: 0.6)
                              : CustomColor.primaryLightTextColor
                                    .withValues(alpha: 0.55),
                        ),
                      ),
                      Obx(
                        () => controller.isCardStatusLoading
                            ? CustomSwitchLoading(
                                color: Get.isDarkMode
                                    ? CustomColor.brightGreenColor
                                    : CustomColor.primaryLightColor,
                              )
                            : Switch(
                                activeThumbColor: Get.isDarkMode
                                    ? CustomColor.brightGreenColor
                                    : CustomColor.primaryLightColor,
                                inactiveThumbColor: CustomColor
                                    .primaryLightTextColor
                                    .withValues(alpha: 0.4),
                                value: controller.isSelected.value,
                                onChanged: ((value) {
                                  controller.cardToggle();
                                }),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DetailsRowWidget extends StatelessWidget {
  const DetailsRowWidget({
    super.key,
    required this.variable,
    required this.value,
    this.showDivider = true,
  });
  final String variable, value;
  final bool showDivider;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.7),
          child: Row(
            crossAxisAlignment: crossStart,
            children: [
              Expanded(
                flex: 4,
                child: TitleHeading4Widget(
                  text: variable,
                  fontSize: Dimensions.headingTextSize4,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor
                            .withValues(alpha: 0.6)
                      : CustomColor.primaryLightTextColor
                            .withValues(alpha: 0.55),
                ),
              ),
              horizontalSpace(Dimensions.widthSize),
              Expanded(
                flex: 6,
                child: CustomTitleHeadingWidget(
                  text: value,
                  maxLines: 2,
                  textAlign: TextAlign.right,
                  textOverflow: TextOverflow.ellipsis,
                  style: CustomStyle.darkHeading4TextStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Get.isDarkMode
                        ? CustomColor.primaryDarkTextColor
                        : CustomColor.primaryTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor.withValues(alpha: 0.7),
          ),
      ],
    );
  }
}
