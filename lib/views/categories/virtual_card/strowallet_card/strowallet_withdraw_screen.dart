import 'dart:io';

import 'package:flutter/services.dart';

import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../backend/utils/custom_snackbar.dart';
import '../../../../controller/categories/virtual_card/strowallet_card/strowallet_withdraw_controller.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../utils/responsive_layout.dart';
import '../../../../widgets/appbar/appbar_widget.dart';

class StrowalletWithdrawScreen extends StatelessWidget {
  const StrowalletWithdrawScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.withdrawCardBalance),
        body: _bodyWidget(context),
      ),
    );
  }

  // Full-height column (no scrolling) — same one-page layout as the fund
  // screen so the Withdraw button never falls below the fold.
  Widget _bodyWidget(BuildContext context) {
    return SafeArea(
      child: StrowalletWithdrawFundWidget(
        buttonText: Strings.withdraw,
      ),
    );
  }
}

class StrowalletWithdrawFundWidget extends StatelessWidget {
  StrowalletWithdrawFundWidget({
    super.key,
    required this.buttonText,
  });
  final String buttonText;
  final controller = Get.put(StrowalletWithdrawFundController());

  @override
  Widget build(BuildContext context) {
    return _bodyWidget(context);
  }

  Column _bodyWidget(BuildContext context) {
    var data = controller.controller.strowalletCardModel.data;
    var cardCharge = data.cardCharge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _inputFieldWidget(context),
        limitWidget(
            balance: data.myCards.isNotEmpty
                ? "${data.myCards.first.balance} ${data.baseCurr}"
                : "0.0 ${data.baseCurr}",
            fee:
                "${cardCharge.fixedCharge} ${data.baseCurr} + ${cardCharge.percentCharge} %",
            limit:
                "${cardCharge.minLimit} ${data.baseCurr} - ${cardCharge.maxLimit} ${data.baseCurr}"),
        const Spacer(),
        _customNumKeyBoardWidget(context),
        _buttonWidget(context),
        verticalSpace(Dimensions.heightSize),
      ],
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
                      style: Get.isDarkMode
                          ? CustomStyle.lightHeading2TextStyle.copyWith(
                              fontSize: Dimensions.headingTextSize3 * 2,
                            )
                          : CustomStyle.darkHeading2TextStyle.copyWith(
                              color: CustomColor.primaryTextColor,
                              fontSize: Dimensions.headingTextSize3 * 2,
                            ),
                      readOnly: true,
                      controller: controller.amountTextController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                            RegExp(r'(^-?\d*\.?\d*)')),
                        LengthLimitingTextInputFormatter(
                          6,
                        ),
                      ],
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
                          color: CustomColor.primaryTextColor
                              .withValues(alpha: 0.7),
                          fontSize: Dimensions.headingTextSize3 * 2,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: Dimensions.widthSize * 0.5,
                  ),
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

  Container _customNumKeyBoardWidget(BuildContext context) {
    return Container(
      // Compact keypad so everything fits on one page (Spacer above
      // absorbs the extra height).
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 0.5),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 10.0,
        childAspectRatio: 3 / 1.5,
        shrinkWrap: true,
        children: List.generate(
          controller.keyboardItemList.length,
          (index) {
            return controller.inputItem(index);
          },
        ),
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
                        if (controller.amountTextController.text.isNotEmpty) {
                          controller.cardWithdrawProcess(context);
                        } else {
                          CustomSnackBar.error(Strings.plzEnterAmount);
                        }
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
          vertical: Dimensions.marginSizeVertical * 0.2),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.7),
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.kDarkBlue),
      child: Row(children: [
        horizontalSpace(Dimensions.widthSize),
        TitleHeading3Widget(
          text: controller.controller.strowalletCardModel.data.baseCurr,
          color: Get.isDarkMode
              ? CustomColor.brightGreenColor
              : CustomColor.primaryLightColor,
          fontWeight: FontWeight.w600,
        ),
        horizontalSpace(Dimensions.widthSize),
      ]),
    );
  }

  // Wise-style muted info card: card balance, fee and limit hints.
  Widget limitWidget({required balance, required fee, required limit}) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.8,
        vertical: Dimensions.marginSizeVertical * 0.6,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.3,
      ),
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
        children: [
          _infoRow(Strings.withdrawCardBalance, balance.toString()),
          _infoDivider(),
          _infoRow(Strings.transferFee, fee.toString()),
          _infoDivider(),
          _infoRow(Strings.limit, limit.toString()),
        ],
      ),
    );
  }

  Widget _infoDivider() {
    return Divider(
      height: Dimensions.heightSize,
      color: Get.isDarkMode
          ? CustomColor.whiteColor.withValues(alpha: 0.08)
          : CustomColor.borderLightColor.withValues(alpha: 0.7),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.5),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: label,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
          ),
          Flexible(
            child: TitleHeading4Widget(
              text: value,
              textAlign: TextAlign.right,
              fontWeight: FontWeight.w700,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
