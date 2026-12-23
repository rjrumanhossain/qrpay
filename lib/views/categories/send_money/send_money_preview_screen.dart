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
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

import '../../../controller/categories/send_money/send_money_controller.dart';
import '../../../language/strings.dart';
import '../../../routes/routes.dart';
import '../../../widgets/others/congratulation_widget.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';

class SendMoneyPreviewScreen extends StatelessWidget {
  SendMoneyPreviewScreen({super.key});

  final controller = Get.put(SendMoneyController());

  // Wise-style muted secondary text.
  Color get _secondaryTextColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _headingColor => Get.isDarkMode
      ? CustomColor.whiteColor
      : CustomColor.primaryTextColor;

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
        _recipientWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 0.9),
        _breakdownWidget(context),
        _buttonWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }

  // Oversized "Review transfer" heading — Wise pattern.
  Widget _headingWidget(BuildContext context) {
    return CustomTitleHeadingWidget(
      text: Strings.reviewTransfer,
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

  // "Sending to" recipient card: avatar + fullname + @username / email.
  Widget _recipientWidget(BuildContext context) {
    final recipient = controller.existUser;
    final fullname = (recipient != null && recipient.fullname.isNotEmpty)
        ? recipient.fullname
        : controller.copyInputController.text;
    final detailsParts = <String>[
      if (recipient != null && recipient.username.isNotEmpty)
        '@${recipient.username}',
      if (recipient != null &&
          recipient.email.isNotEmpty &&
          recipient.email != fullname)
        recipient.email,
    ];
    final details = detailsParts.join('  ·  ');

    return Column(
      crossAxisAlignment: crossStart,
      children: [
        TitleHeading5Widget(
          text: Strings.sendingTo,
          fontWeight: FontWeight.w600,
          color: _secondaryTextColor,
        ),
        verticalSpace(Dimensions.heightSize * 0.7),
        Container(
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.66),
          decoration: _cardDecoration,
          child: Row(
            children: [
              _avatarWidget(recipient?.userImage ?? ''),
              horizontalSpace(Dimensions.widthSize * 1.4),
              Expanded(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    CustomTitleHeadingWidget(
                      text: fullname,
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
                    if (details.isNotEmpty) ...[
                      verticalSpace(Dimensions.heightSize * 0.25),
                      CustomTitleHeadingWidget(
                        text: details,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        style: (Get.isDarkMode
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
  }

  Widget _avatarWidget(String imageUrl) {
    final size = Dimensions.iconSizeLarge * 2.2;
    if (imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: CustomColor.kDarkBlue,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.person_rounded,
          size: size * 0.55,
          color: CustomColor.primaryLightColor,
        ),
      );
    }
    return AppNetworkImage(
      url: imageUrl,
      width: size,
      height: size,
      shape: BoxShape.circle,
      backgroundColor: CustomColor.kDarkBlue,
    );
  }

  // Fee breakdown card: you send / fee / total payable, then the emphasized
  // "recipient gets" row. Same-currency wallet transfer, so the recipient
  // gets the entered amount.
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
          _breakdownRow(Strings.youSend, amountText),
          _breakdownRow(Strings.transferFee, feeText),
          _breakdownRow(Strings.totalPayable, payableText),
          Divider(
            height: Dimensions.heightSize,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
          _breakdownRow(Strings.recipientGets, amountText, emphasized: true),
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
                    controller.sendMoneyProcess(context).then((value) {
                      if (context.mounted) {
                        StatusScreen.show(
                          context: context,
                          subTitle: Strings.yourmoneySenSuccess,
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
