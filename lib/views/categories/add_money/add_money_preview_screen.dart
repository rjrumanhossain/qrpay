import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/controller/app_settings/app_settings_controller.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

import '../../../controller/categories/deposit/deposti_controller.dart';
import '../../../language/strings.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../../../widgets/others/limit_information_widget.dart';

class DepositPreviewScreen extends StatelessWidget {
  DepositPreviewScreen({super.key});

  final controller = Get.put(DepositController());

  // ---- Wise-style palette helpers -----------------------------------------
  bool get _dark => Get.isDarkMode;

  Color get _secondaryTextColor => _dark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _headingColor =>
      _dark ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  Color get _emphasizedColor =>
      _dark ? CustomColor.brightGreenColor : CustomColor.primaryLightColor;

  BoxDecoration get _cardDecoration => BoxDecoration(
        color:
            _dark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(
          color: _dark
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        backgroundColor: _dark
            ? CustomColor.primaryDarkScaffoldBackgroundColor
            : CustomColor.whiteColor,
        appBar: const AppBarWidget(text: Strings.reviewPayment),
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
        _methodWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 0.9),
        _breakdownWidget(context),
        verticalSpace(Dimensions.heightSize),
        _limitInformation(context),
        _buttonWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }

  Widget _headingWidget(BuildContext context) {
    return CustomTitleHeadingWidget(
      text: Strings.reviewPayment,
      style: (_dark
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

  // "Payment method" summary: gateway logo + name + type.
  Widget _methodWidget(BuildContext context) {
    return Obx(() {
      final name = controller.selectedCurrencyName.value;
      final type = controller.selectedCurrencyType.value;
      return Column(
        crossAxisAlignment: crossStart,
        children: [
          TitleHeading5Widget(
            text: Strings.paymentMethod,
            fontWeight: FontWeight.w600,
            color: _secondaryTextColor,
          ),
          verticalSpace(Dimensions.heightSize * 0.7),
          Container(
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
            decoration: _cardDecoration,
            child: Row(
              children: [
                _gatewayLogo(),
                horizontalSpace(Dimensions.widthSize * 1.4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: crossStart,
                    children: [
                      CustomTitleHeadingWidget(
                        text: name,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        style: (_dark
                                ? CustomStyle.darkHeading3TextStyle
                                : CustomStyle.lightHeading3TextStyle)
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          color: _headingColor,
                        ),
                      ),
                      if (type.toString().isNotEmpty) ...[
                        verticalSpace(Dimensions.heightSize * 0.25),
                        CustomTitleHeadingWidget(
                          text: type,
                          maxLines: 1,
                          textOverflow: TextOverflow.ellipsis,
                          style: (_dark
                                  ? CustomStyle.darkHeading5TextStyle
                                  : CustomStyle.lightHeading5TextStyle)
                              .copyWith(
                            fontWeight: FontWeight.w500,
                            color: _secondaryTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _gatewayLogo() {
    final double size = Dimensions.iconSizeLarge * 2.2;
    dynamic currency;
    for (final c in controller.currencyList) {
      if (c.id == controller.selectedCurrencyId.value) {
        currency = c;
        break;
      }
    }
    final String base = Get.isRegistered<AppSettingsController>()
        ? Get.find<AppSettingsController>().baseUrl.value
        : '';
    final String path = controller.gatewayImagePath.value;
    final String img = (currency?.image ?? '').toString();
    final String url = (base.isNotEmpty && path.isNotEmpty && img.isNotEmpty)
        ? '$base$path/$img'
        : '';
    if (url.isEmpty) {
      final String name = controller.selectedCurrencyName.value;
      final String initial =
          name.isNotEmpty ? name[0].toUpperCase() : '?';
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CustomColor.kDarkBlue,
          borderRadius: BorderRadius.circular(Dimensions.radius),
        ),
        child: CustomTitleHeadingWidget(
          text: initial,
          style: CustomStyle.darkHeading2TextStyle.copyWith(
            color: CustomColor.primaryLightColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return AppNetworkImage(
      url: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      radius: Dimensions.radius,
      backgroundColor: CustomColor.kDarkBlue,
    );
  }

  // Fee breakdown: amount / charge / (exchange rate) / you get / total payable.
  Widget _breakdownWidget(BuildContext context) {
    return Obx(() {
      final bool showExchange = controller.rate.value != 1.0;
      final String exchange =
          "1 ${controller.baseCurrency.value} = ${(controller.crypto.value == 1 ? controller.rate.value.toStringAsFixed(8) : controller.rate.value.toStringAsFixed(2))} ${controller.currencyWalletCode.value}";
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.66,
          vertical: Dimensions.paddingSize * 0.4,
        ),
        decoration: _cardDecoration,
        child: Column(
          children: [
            _breakdownRow(Strings.amount, controller.enteredAmount),
            _breakdownRow(Strings.feesAndCharges, controller.transferFeeAmount),
            if (showExchange) _breakdownRow(Strings.exchangeRate, exchange),
            _breakdownRow(Strings.youGet, controller.youWillGet),
            Divider(
              height: Dimensions.heightSize,
              thickness: 1,
              color: _dark
                  ? CustomColor.whiteColor.withValues(alpha: 0.08)
                  : CustomColor.borderLightColor,
            ),
            _breakdownRow(Strings.totalPayable, controller.payableAmount,
                emphasized: true),
          ],
        ),
      );
    });
  }

  Widget _breakdownRow(String label, String value, {bool emphasized = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.heightSize * (emphasized ? 0.6 : 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: mainSpaceBet,
        children: [
          Flexible(
            child: TitleHeading4Widget(
              text: label,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              color: emphasized ? _emphasizedColor : _secondaryTextColor,
            ),
          ),
          horizontalSpace(Dimensions.widthSize),
          Flexible(
            child: CustomTitleHeadingWidget(
              text: value,
              textAlign: TextAlign.right,
              maxLines: 2,
              textOverflow: TextOverflow.ellipsis,
              style: (_dark
                      ? CustomStyle.darkHeading4TextStyle
                      : CustomStyle.lightHeading4TextStyle)
                  .copyWith(
                fontSize: emphasized
                    ? Dimensions.headingTextSize3 * 1.1
                    : Dimensions.headingTextSize4,
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                color: emphasized ? _emphasizedColor : _headingColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 2),
      child: PrimaryButton(
        title: Strings.confirm,
        onPressed: () {
          if (controller.selectedCurrencyType.value.contains("AUTOMATIC")) {
            if (controller.selectedCurrencyAlias.contains('paypal')) {
              controller.goToWebPaymentViewScreen();
            } else if (controller.selectedCurrencyAlias.contains(
              'flutterwave',
            )) {
              debugPrint("_______________2.2 flutterwave");
              controller.goToWebFlutterWavePaymentViewScreen();
            } else if (controller.selectedCurrencyAlias.contains('stripe')) {
              controller.goToStripeScreen();
            } else if (controller.selectedCurrencyAlias.contains('razorpay')) {
              controller.goToRazorPayScreen();
            } else if (controller.selectedCurrencyAlias.contains('pagadito')) {
              controller.goToPagaditoWebPaymentScreen();
            } else if (controller.selectedCurrencyAlias.contains('ssl')) {
              controller.goToSslScreen();
            } else if (controller.selectedCurrencyAlias.contains('coingate')) {
              controller.goToCoinGateScreen();
            } else if (controller.selectedCurrencyAlias.contains(
              'perfect-money',
            )) {
              controller.goToPerfectMoneyScreen();
            } else if (controller.selectedCurrencyAlias.contains('paystack')) {
              controller.goToPayStackScreen();
            } else if (controller.selectedCurrencyAlias.contains('bkash')) {
              controller.goToBkashScreen();
            } else if (controller.selectedCurrencyAlias.contains('authorize')) {
              controller.goToAuthorizeScreen();
            } else if (controller.selectedCurrencyAlias.contains('tatum')) {
              controller.goToTatumScreen();
            }
          } else if (controller.selectedCurrencyType.value.contains("MANUAL")) {
            controller.goToManualSendMoneyManualScreen();
          }
        },
      ),
    );
  }

  LimitInformationWidget _limitInformation(BuildContext context) {
    return LimitInformationWidget(
      showDailyLimit: controller.dailyLimit.value == 0.0 ? false : true,
      showMonthlyLimit: controller.monthlyLimit.value == 0.0 ? false : true,
      transactionLimit:
          '${controller.limitMin.value.toStringAsFixed(2)} - ${controller.limitMax.value.toStringAsFixed(2)} ${controller.baseCurrency.value}',
      dailyLimit:
          '${controller.dailyLimit.value.toStringAsFixed(2)} ${controller.baseCurrency.value}',
      monthlyLimit:
          '${controller.monthlyLimit.value} ${controller.baseCurrency.value}',
      remainingMonthLimit:
          '${controller.remainingController.remainingMonthLyLimit.value} ${controller.baseCurrency.value}',
      remainingDailyLimit:
          '${controller.remainingController.remainingDailyLimit.value} ${controller.baseCurrency.value}',
    );
  }
}
