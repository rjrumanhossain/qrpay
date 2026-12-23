import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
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

import '../../../controller/categories/agent_moneyout/agent_moneyout_controller.dart';
import '../../../language/strings.dart';
import '../../../routes/routes.dart';
import '../../../widgets/others/congratulation_widget.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';

class AgentMoneyScreenPreviewScreen extends StatelessWidget {
  AgentMoneyScreenPreviewScreen({super.key});

  final controller = Get.put(AgentMoneyOutController());

  Color get _secondaryTextColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _headingColor =>
      Get.isDarkMode ? CustomColor.whiteColor : CustomColor.primaryTextColor;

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
        _agentWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 0.9),
        _breakdownWidget(context),
        _buttonWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }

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

  // Agent identity card: storefront avatar + agent email (only field the
  // check-agent API returns) with a verified badge.
  Widget _agentWidget(BuildContext context) {
    final email = controller.copyInputController.text;
    final size = Dimensions.iconSizeLarge * 2.2;
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        TitleHeading5Widget(
          text: Strings.agentMoneyOut,
          fontWeight: FontWeight.w600,
          color: _secondaryTextColor,
        ),
        verticalSpace(Dimensions.heightSize * 0.7),
        Container(
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.66),
          decoration: _cardDecoration,
          child: Row(
            children: [
              Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  color: CustomColor.kDarkBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.storefront_rounded,
                  size: size * 0.52,
                  color: CustomColor.primaryLightColor,
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 1.4),
              Expanded(
                child: CustomTitleHeadingWidget(
                  text: email,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                  style: (Get.isDarkMode
                          ? CustomStyle.darkHeading3TextStyle
                          : CustomStyle.lightHeading3TextStyle)
                      .copyWith(
                    fontWeight: FontWeight.w700,
                    color: _headingColor,
                  ),
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 0.5),
              Icon(
                Icons.verified_rounded,
                size: Dimensions.iconSizeDefault,
                color: CustomColor.successColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Fee breakdown: cash-out amount / fee / total payable, then the emphasized
  // "recipient received" row.
  Widget _breakdownWidget(BuildContext context) {
    final amountText =
        '${controller.amountController.text} ${controller.baseCurrency.value}';
    final feeText =
        '${controller.totalFee.value.toStringAsFixed(2)} ${controller.baseCurrency.value}';
    final payableText =
        '${(double.parse(controller.amountController.text.isNotEmpty ? controller.amountController.text : '0.0') + controller.totalFee.value)} ${controller.baseCurrency.value}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.66,
        vertical: Dimensions.paddingSize * 0.4,
      ),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _breakdownRow(Strings.amount, amountText),
          _breakdownRow(Strings.feesAndCharges, feeText),
          _breakdownRow(Strings.totalPayable, payableText),
          Divider(
            height: Dimensions.heightSize,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
          _breakdownRow(Strings.recipientReceived, amountText,
              emphasized: true),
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
      child: Obx(
        () => controller.isSendMoneyLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.confirm,
                onPressed: () {
                  // Verify the wallet PIN right before the money moves.
                  Get.find<SetUpPinController>().showPinDialog(context,
                      onSuccess: () {
                    controller.moneyOutProcess(context).then((value) {
                      if (context.mounted) {
                        StatusScreen.show(
                          context: context,
                          subTitle:
                              controller.agentMoneyModel.message.success.first,
                          onPressed: () {
                            Get.offAllNamed(Routes.bottomNavBarScreen);
                          },
                        );
                      }
                    });
                  });
                },
              ),
      ),
    );
  }
}
