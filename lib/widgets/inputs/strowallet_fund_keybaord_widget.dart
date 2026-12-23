import 'dart:io';

import 'package:flutter/services.dart';

import '../../backend/utils/custom_loading_api.dart';
import '../../backend/utils/custom_snackbar.dart';
import '../../controller/categories/virtual_card/strowallet_card/add_fund_strowallet_controller.dart';
import '../../controller/navbar/dashboard_controller.dart';
import '../../utils/basic_screen_imports.dart';

class StrowalletAddFundWidget extends StatelessWidget {
  StrowalletAddFundWidget({
    super.key,
    required this.buttonText,
  });
  final String buttonText;
  final controller = Get.put(StrowalletAddFundController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.isLoadingCharge
        ? const CustomLoadingAPI()
        : _bodyWidget(context));
  }

  Column _bodyWidget(BuildContext context) {
    var data = Get.find<DashBoardController>().dashBoardModel.data;
    var cardCharge = data.cardReloadCharge;

    // Everything must fit on one page without scrolling: the Spacer soaks
    // up the leftover height so the keypad + button stay pinned above the
    // bottom edge.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _inputFieldWidget(context),
        limitWidget(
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
                          color: CustomColor.primaryTextColor.withValues(alpha: 0.7),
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
      // Keep the keypad compact enough that the Proceed button below it
      // never falls off-screen (the Spacer above handles extra height).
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
                          controller.addFundProcess(context);
                        } else {
                          CustomSnackBar.error("Strings.plzEnterAmount");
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
          text: controller.cardChargesModel.data.baseCurr,
          color: Get.isDarkMode
              ? CustomColor.brightGreenColor
              : CustomColor.primaryLightColor,
          fontWeight: FontWeight.w600,
        ),
        horizontalSpace(Dimensions.widthSize),
      ]),
    );
  }
}

// Wise-style muted info card: transfer fee + limit hints in a bordered card.
Widget limitWidget({required fee, required limit}) {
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
        strowalletInfoRow(Strings.transferFee, fee.toString()),
        Divider(
          height: Dimensions.heightSize,
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor.withValues(alpha: 0.7),
        ),
        strowalletInfoRow(Strings.limit, limit.toString()),
      ],
    ),
  );
}

/// Shared muted label / bold value row used by the Wise info cards on the
/// strowallet add-fund and withdraw screens.
Widget strowalletInfoRow(String label, String value) {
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
