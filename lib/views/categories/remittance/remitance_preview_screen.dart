import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';

import '../../../backend/utils/custom_loading_api.dart';
import '../../../controller/categories/remittance/remitance_controller.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';
import '../../../language/strings.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/custom_style.dart';
import '../../../widgets/text_labels/custom_title_heading_widget.dart';
import '../../../widgets/text_labels/title_heading4_widget.dart';

class RemittancePreviewScreen extends StatelessWidget {
  RemittancePreviewScreen({super.key});

  final controller = Get.put(RemittanceController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
        mobileScaffold: Scaffold(
      appBar: const AppBarWidget(text: Strings.preview),
      body: _bodyWidget(context),
    ));
  }

  // ------------------------- shared styling helpers -------------------------

  Color get _headingColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor
      : CustomColor.primaryTextColor;

  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _accentColor => Get.isDarkMode
      ? CustomColor.brightGreenColor
      : CustomColor.primaryLightColor;

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.12)
              : CustomColor.borderLightColor,
        ),
      );

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.8),
      physics: const BouncingScrollPhysics(),
      children: [
        verticalSpace(Dimensions.heightSize),
        _headingWidget(context),
        verticalSpace(Dimensions.heightSize * 0.8),
        _amountWidget(context),
        verticalSpace(Dimensions.heightSize * 1.6),
        _recipientWidget(context),
        verticalSpace(Dimensions.heightSize * 1.4),
        _breakdownWidget(context),
        _buttonWidget(context),
      ],
    );
  }

  /// "Review Transfer" — near-black w800, dashboard-style.
  Widget _headingWidget(BuildContext context) {
    return CustomTitleHeadingWidget(
      text: Strings.reviewTransfer,
      style: CustomStyle.lightHeading1TextStyle.copyWith(
        fontSize: Dimensions.headingTextSize1 * 1.05,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: _headingColor,
      ),
    );
  }

  /// Hero: small grey "You Send" label over the big w800 amount.
  Widget _amountWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        CustomTitleHeadingWidget(
          text: Strings.youSend,
          style: CustomStyle.lightHeading4TextStyle.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
            color: _mutedColor,
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.3),
        CustomTitleHeadingWidget(
          text:
              "${controller.amountController.text} ${controller.baseCurrency.value}",
          style: CustomStyle.lightHeading1TextStyle.copyWith(
            fontSize: Dimensions.headingTextSize4 * 2.4,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.0,
            color: _headingColor,
          ),
        ),
      ],
    );
  }

  /// "Sending To" card: soft-green initial avatar + recipient name + method.
  Widget _recipientWidget(BuildContext context) {
    final String name = controller.selectedRecipient.value;
    final String initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : "?";
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        CustomTitleHeadingWidget(
          text: Strings.sendingTo,
          style: CustomStyle.lightHeading4TextStyle.copyWith(
            fontWeight: FontWeight.w600,
            color: _mutedColor,
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.6),
        Container(
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
          decoration: _cardDecoration,
          child: Row(
            children: [
              Container(
                width: Dimensions.iconSizeLarge * 1.8,
                height: Dimensions.iconSizeLarge * 1.8,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Get.isDarkMode
                      ? CustomColor.brightGreenColor.withValues(alpha: 0.15)
                      : CustomColor.kDarkBlue,
                ),
                child: Text(
                  initial,
                  style: CustomStyle.lightHeading3TextStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _accentColor,
                  ),
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CustomStyle.lightHeading3TextStyle.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _headingColor,
                      ),
                    ),
                    verticalSpace(Dimensions.heightSize * 0.2),
                    Text(
                      "${controller.selectedMethod.value} • ${controller.selectedReceivingCountry.value}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CustomStyle.lightHeading5TextStyle.copyWith(
                        fontWeight: FontWeight.w500,
                        color: _mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Wise-style breakdown card: send amount, fee, total payable, exchange
  /// rate, then the emphasized "Recipient Gets" row.
  Widget _breakdownWidget(BuildContext context) {
    final data = controller.remittanceInfoModel.data.remittanceCharge;
    final double amount = double.parse(controller.amountController.text);
    final double cardChare = double.parse(data.fixedCharge.toString());
    final double percentCharge = (amount / 100) * data.percentCharge;
    final double totalPayable = amount + (cardChare + percentCharge);

    final double fromRate = controller.fromCountriesRate.value;
    final double toRate = controller.toCountriesRate.value;
    final double rate = fromRate > 0 ? toRate / fromRate : toRate;

    final String currency = controller.baseCurrency.value;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.35,
      ),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          _breakdownRow(
            label: Strings.youSend,
            value: "${amount.toStringAsFixed(2)} $currency",
          ),
          _breakdownRow(
            label: Strings.transferFee,
            value:
                "${controller.totalFee.value.toStringAsFixed(4)} $currency",
          ),
          _breakdownRow(
            label: Strings.totalPayable,
            value: "${totalPayable.toStringAsFixed(2)} $currency",
          ),
          _breakdownRow(
            label: Strings.exchangeRate,
            value:
                "1 ${controller.selectedSendingCountryCode.value} = ${rate.toStringAsFixed(4)} ${controller.selectedReceivingCountryCode.value}",
          ),
          Divider(
            height: Dimensions.heightSize * 1.4,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.12)
                : CustomColor.borderLightColor,
          ),
          _breakdownRow(
            label: Strings.recipientGets,
            value:
                "${controller.recipientGetController.text} ${controller.selectedReceivingCountryCode.value}",
            emphasized: true,
          ),
        ],
      ),
    );
  }

  Widget _breakdownRow({
    required String label,
    required String value,
    bool emphasized = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.45),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        crossAxisAlignment: crossCenter,
        children: [
          TitleHeading4Widget(
            text: label,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized ? _accentColor : _mutedColor,
          ),
          horizontalSpace(Dimensions.widthSize),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: emphasized
                  ? CustomStyle.lightHeading3TextStyle.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _accentColor,
                    )
                  : CustomStyle.lightHeading4TextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _headingColor,
                    ),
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
      child: Obx(
        () => controller.isRemittanceConfirm
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.confirm,
                onPressed: () {
                  // Verify the wallet PIN right before the money moves.
                  Get.find<SetUpPinController>().showPinDialog(context,
                      onSuccess: () {
                    controller.remittanceConfirmProcess(context);
                  });
                },
              ),
      ),
    );
  }
}
