import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/custom_style.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../language/strings.dart';
import '../../../../routes/routes.dart';
import '../../../../widgets/others/congratulation_widget.dart';

class AddFundPreviewScreen extends StatelessWidget {
  const AddFundPreviewScreen({super.key});

  // Wise-style muted secondary text (labels / hints).
  Color get _secondaryTextColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _headingColor =>
      Get.isDarkMode ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  // Standard Wise card surface: white / dark + soft border, no heavy shadow.
  BoxDecoration get _cardDecoration => BoxDecoration(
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

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        backgroundColor: Get.isDarkMode
            ? CustomColor.primaryDarkScaffoldBackgroundColor
            : CustomColor.whiteColor,
        appBar: const AppBarWidget(text: Strings.preview),
        body: _bodyWidget(context),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.8),
      physics: const BouncingScrollPhysics(),
      children: [
        verticalSpace(Dimensions.marginSizeVertical * 0.4),
        _headingWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
        _amountWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 0.9),
        _breakdownWidget(context),
        _buttonWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }

  // Oversized "Review payment" heading — Wise pattern.
  Widget _headingWidget(BuildContext context) {
    return CustomTitleHeadingWidget(
      text: Strings.reviewPayment,
      style: (Get.isDarkMode
              ? CustomStyle.darkHeading1TextStyle
              : CustomStyle.lightHeading1TextStyle)
          .copyWith(
        fontSize: Dimensions.headingTextSize1 * 1.35,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: _headingColor,
      ),
    );
  }

  // "You pay" hero amount card.
  Widget _amountWidget(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSize * 1.1),
      decoration: _cardDecoration,
      child: Column(
        mainAxisAlignment: mainCenter,
        children: [
          TitleHeading5Widget(
            text: Strings.youPay,
            fontWeight: FontWeight.w600,
            color: _secondaryTextColor,
          ),
          verticalSpace(Dimensions.heightSize * 0.4),
          CustomTitleHeadingWidget(
            text: Strings.usd100,
            textAlign: TextAlign.center,
            style: CustomStyle.darkHeading1TextStyle.copyWith(
              fontSize: Dimensions.headingTextSize4 * 2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: Get.isDarkMode
                  ? CustomColor.brightGreenColor
                  : CustomColor.primaryLightColor,
            ),
          ),
        ],
      ),
    );
  }

  // Fee breakdown card: entered amount / fee / received, then emphasized total.
  Widget _breakdownWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.66,
        vertical: Dimensions.paddingSize * 0.4,
      ),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _breakdownRow(Strings.enterAmount, Strings.usd100),
          _breakdownRow(Strings.transferFee, Strings.uSD2),
          _breakdownRow(Strings.recipientReceived, Strings.uSD98),
          Divider(
            height: Dimensions.heightSize,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
          _breakdownRow(Strings.totalPayable, Strings.usd102, emphasized: true),
        ],
      ),
    );
  }

  Widget _breakdownRow(String label, String value, {bool emphasized = false}) {
    final emphasizedColor = Get.isDarkMode
        ? CustomColor.brightGreenColor
        : CustomColor.primaryLightColor;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.heightSize * (emphasized ? 0.6 : 0.5),
      ),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: label,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized ? emphasizedColor : _secondaryTextColor,
          ),
          CustomTitleHeadingWidget(
            text: value,
            style: (Get.isDarkMode
                    ? CustomStyle.darkHeading4TextStyle
                    : CustomStyle.lightHeading4TextStyle)
                .copyWith(
              fontSize: emphasized
                  ? Dimensions.headingTextSize3 * 1.1
                  : Dimensions.headingTextSize4,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              color: emphasized ? emphasizedColor : _headingColor,
            ),
          ),
        ],
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 2,
      ),
      child: PrimaryButton(
          title: Strings.confirm,
          onPressed: () {
            StatusScreen.show(
                context: context,
                subTitle: Strings.addMoneySuccessfully.tr,
                onPressed: () {
                  Get.toNamed(
                    Routes.bottomNavBarScreen,
                  );
                });
          }),
    );
  }
}
