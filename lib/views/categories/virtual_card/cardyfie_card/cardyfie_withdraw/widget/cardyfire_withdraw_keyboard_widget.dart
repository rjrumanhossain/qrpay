part of '../cardyfie_withdraw_screen.dart';

class CardyfieWithdrawFundWidget extends StatelessWidget {
  CardyfieWithdrawFundWidget({super.key, required this.buttonText});
  final String buttonText;
  final controller = Get.put(CardyfieWithdrawFundController());
  final walletController = Get.put(VirtualCardyfieCardController());
  @override
  Widget build(BuildContext context) {
    return _bodyWidget(context);
  }

  Column _bodyWidget(BuildContext context) {
    // var data = controller.cardChargesModel.data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _inputFieldWidget(context),
        _limitWidget(context),
        verticalSpace(Dimensions.heightSize),
        _walletDropDownWidget(context),
        _customNumKeyBoardWidget(context),
        _buttonWidget(context),
      ],
    );
  }

  Padding _walletDropDownWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          CustomTitleHeadingWidget(
            text: Strings.selectWallet,
            style: CustomStyle.darkHeading4TextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: CustomColor.primaryLightTextColor,
            ),
          ),
          verticalSpace(Dimensions.paddingSize * 0.3),
          Obx(
            () => Container(
              margin: EdgeInsets.only(bottom: Dimensions.heightSize),
              child: CustomDropDown<UserWallet>(
                dropDownColor: CustomColor.whiteColor,

                items: walletController.walletsList,
                hint: walletController.selectMainWallet.value!.title,
                onChanged: (value) {
                  walletController.selectMainWallet.value = value!;
                  walletController.fromCurrency.value = value.currency.code
                      .toString();
                  controller.fromCurrencyRate.value = double.parse(
                    value.currency.rate.toString(),
                  );

                  controller.calculation();
                },

                padding: EdgeInsets.only(
                  left: Dimensions.paddingSize * 0.5,
                  right: Dimensions.paddingSize * 0.4,
                ),
                titleTextColor: CustomColor.blackColor,
                borderEnable: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container _inputFieldWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        right: Dimensions.marginSizeHorizontal * 0.5,
        top: Dimensions.marginSizeVertical * 2,
      ),
      alignment: Alignment.topCenter,
      height: Dimensions.inputBoxHeight,
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.45,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: Dimensions.widthSize * 0.7),
                  Expanded(
                    child: TextFormField(
                      style: CustomStyle.lightHeading2TextStyle.copyWith(
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor
                            : CustomColor.primaryTextColor,
                        fontSize: Dimensions.headingTextSize3 * 2,
                      ),

                      readOnly: true,
                      controller: controller.amountTextController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      // inputFormatters: <TextInputFormatter>[
                      //   FilteringTextInputFormatter.allow(
                      //       RegExp(r'(^-?\d*\.?\d*)')),
                      //   LengthLimitingTextInputFormatter(
                      //     6,
                      //   ),
                      // ],
                      validator: (String? value) {
                        if (value!.isEmpty) {
                          return Strings.pleaseFillOutTheField;
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0.0',
                        hintStyle: CustomStyle.darkHeading2TextStyle.copyWith(
                          color: Get.isDarkMode
                              ? CustomColor.primaryDarkTextColor
                                    .withValues(alpha: 0.5)
                              : CustomColor.primaryTextColor.withValues(
                                  alpha: 0.45,
                                ),
                          fontSize: Dimensions.headingTextSize3 * 2,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: Dimensions.widthSize * 0.5),
                ],
              ),
            ),
          ),
          SizedBox(width: Dimensions.widthSize * 0.7),
          _currencyDropDownWidget(context),
        ],
      ),
    );
  }

  // _walletDropDownWidget(BuildContext context) {
  //   return Container(
  //     margin: EdgeInsets.symmetric(
  //       vertical: Dimensions.marginSizeVertical * 0.8,
  //       horizontal: Dimensions.marginSizeHorizontal * 0.8,
  //     ),
  //     child: CustomDropDown<UserWallet>(
  //       items: controller.walletsList,
  //       onChanged: (calue) {},
  //       hint: 'Select User Wallet',
  //     ),
  //   );
  // }

  Container _customNumKeyBoardWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 0.1),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 10.0,
        childAspectRatio: 3 / 1.7,
        shrinkWrap: true,
        children: List.generate(controller.keyboardItemList.length, (index) {
          return controller.inputItem(index);
        }),
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: Dimensions.marginSizeHorizontal * 0.8,
        right: Dimensions.marginSizeHorizontal * 0.8,
        top: Platform.isAndroid ? Dimensions.marginSizeVertical * 1.8 : 0.0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => controller.isLoading
                  ? const CustomLoadingAPI()
                  : PrimaryButton(
                      title: buttonText,
                      onPressed: () {
                        Get.find<SetUpPinController>().showPinDialog(
                          context,
                          onSuccess: () {
                            if (controller
                                .amountTextController
                                .text
                                .isNotEmpty) {
                              controller.cardWithdrawProcess(context);
                            } else {
                              CustomSnackBar.error(Strings.plzEnterAmount);
                            }
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Container _currencyDropDownWidget(BuildContext context) {
    return Container(
      height: Dimensions.buttonHeight * 0.65,
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.1,
        vertical: Dimensions.marginSizeVertical * 0.2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radius * 2),
        color: CustomColor.primaryLightColor,
      ),
      child: Row(
        children: [
          horizontalSpace(Dimensions.widthSize),
          TitleHeading3Widget(
            text: walletController
                .cardyfieCardModel
                .data
                .supportedCurrency
                .first
                .currencyCode,
            color: CustomColor.whiteColor,
            fontWeight: FontWeight.w500,
          ),
          horizontalSpace(Dimensions.widthSize),
        ],
      ),
    );
  }

  Widget limitWidget({required fee, required limit}) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: Dimensions.marginSizeVertical * 0.2,
        horizontal: Dimensions.marginSizeHorizontal,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Row(
            mainAxisAlignment: mainCenter,
            children: [
              CustomTitleHeadingWidget(
                text: Strings.transferFee,
                textAlign: TextAlign.left,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: Dimensions.headingTextSize5,
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode
                      ? CustomColor.primaryTextColor
                      : CustomColor.primaryDarkTextColor,
                ),
              ),
              Text(
                " : $fee ",
                textAlign: TextAlign.left,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: Dimensions.headingTextSize5,
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode
                      ? CustomColor.primaryTextColor
                      : CustomColor.primaryDarkTextColor,
                ),
              ),
            ],
          ),
          verticalSpace(Dimensions.heightSize * 0.2),
          Row(
            mainAxisAlignment: mainCenter,
            children: [
              CustomTitleHeadingWidget(
                text: Strings.limit,
                textAlign: TextAlign.left,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: Dimensions.headingTextSize5,
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode
                      ? CustomColor.primaryTextColor
                      : CustomColor.primaryDarkTextColor,
                ),
              ),
              Text(
                " : $limit",
                textAlign: TextAlign.left,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: Dimensions.headingTextSize5,
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode
                      ? CustomColor.primaryTextColor
                      : CustomColor.primaryDarkTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Obx _limitWidget(BuildContext context) {
    return Obx(
      () => Container(
        margin: EdgeInsets.symmetric(
          horizontal: Dimensions.marginSizeHorizontal * 0.8,
          vertical: Dimensions.marginSizeVertical * 0.6,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.66,
          vertical: Dimensions.paddingSize * 0.4,
        ),
        decoration: cardyfieWithdrawCardDecoration(),
        child: Column(
          children: [
            cardyfieWithdrawInfoRow(
              Strings.exchangeRate,
              "1 ${walletController.fromCurrency.value} = ${controller.exchangeRate.value.toStringAsFixed(8)} ${walletController.fromCurrency.value}",
            ),
            cardyfieWithdrawInfoRow(
              Strings.charge,
              "${controller.depositCharge.value.toStringAsFixed(2)} ${walletController.fromCurrency.value} +  ${controller.percentCharge.value.toStringAsFixed(2)} %",
            ),
            cardyfieWithdrawInfoRow(
              Strings.totalCharge,
              "${controller.totalCharge.value.toStringAsFixed(8)} ${walletController.fromCurrency.value}",
            ),
            cardyfieWithdrawInfoRow(
              Strings.limit,
              "${walletController.minLimit.value.toStringAsFixed(2)} ${walletController.supportedCurrencyCode.value} - ${walletController.maxLimit.value.toStringAsFixed(2)}  ${walletController.supportedCurrencyCode.value}",
            ),
            cardyfieWithdrawInfoRow(
              Strings.remainingDailyLimit,
              "${walletController.remainingController.remainingDailyLimit.value.toStringAsFixed(2)} ${walletController.supportedCurrencyCode.value} ",
            ),
            cardyfieWithdrawInfoRow(
              Strings.remainingMonthlyLimit,
              "${walletController.remainingController.remainingMonthLyLimit.value.toStringAsFixed(2)} ${walletController.supportedCurrencyCode.value} ",
              showDivider: false,
            ),
          ],
        ),
      ),
    );
  }
}

// Shared Wise card decoration for the Cardyfie withdraw chrome.
BoxDecoration cardyfieWithdrawCardDecoration() => BoxDecoration(
  color: Get.isDarkMode
      ? CustomColor.primaryBGDarkColor
      : CustomColor.whiteColor,
  borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
  border: Border.all(
    color: Get.isDarkMode
        ? CustomColor.whiteColor.withValues(alpha: 0.08)
        : CustomColor.borderLightColor,
  ),
);

// Label (muted) left, value (near-black bold) right, with a divider.
Widget cardyfieWithdrawInfoRow(
  String label,
  String value, {
  bool showDivider = true,
}) {
  return Column(
    children: [
      Padding(
        padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.55),
        child: Row(
          crossAxisAlignment: crossStart,
          children: [
            Expanded(
              flex: 4,
              child: TitleHeading5Widget(
                text: label,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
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
                style: CustomStyle.darkHeading5TextStyle.copyWith(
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
