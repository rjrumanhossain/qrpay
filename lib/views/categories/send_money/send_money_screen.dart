import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/custom_assets/assets.gen.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';
import 'package:qrpay/widgets/inputs/input_with_dropdown.dart';

import '../../../controller/categories/send_money/send_money_controller.dart';
import '../../../language/language_controller.dart';
import '../../../language/strings.dart';
import '../../../widgets/inputs/copy_with_input.dart';
import '../../../widgets/others/limit_information_widget.dart';
import '../../../widgets/others/limit_widget.dart';
import '../../../widgets/text_labels/title_heading5_widget.dart';

class MoneyTransferScreen extends StatelessWidget {
  MoneyTransferScreen({super.key});

  final controller = Get.put(SendMoneyController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.sendMoney),
        body: Obx(
          () => controller.isLoading
              ? const CustomLoadingAPI()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.9),
      physics: const BouncingScrollPhysics(),
      children: [
        _inputWidget(context),
        Obx(() {
          return LimitWidget(
              fee:
                  '${controller.totalFee.value.toStringAsFixed(4)} ${controller.baseCurrency.value}',
              limit:
                  '${controller.limitMin} - ${controller.limitMax} ${controller.baseCurrency.value}');
        }),
        _limitInformation(context),
        _buttonWidget(context),
      ],
    );
  }

  Container _inputWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 1.6),
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CopyInputWidget(
                  suffixIcon: Assets.icon.scan,
                  suffixColor: CustomColor.whiteColor,
                  onTap: () {
                    Get.toNamed(Routes.qRCodeScreen);
                  },
                  controller: controller.copyInputController,
                  hint: Strings.enterEmailAddress,
                  label: Strings.emailAddress,
                ),
                Obx(() {
                  return TitleHeading5Widget(
                    text: controller.checkUserMessage.value,
                    color: controller.isValidUser.value
                        ? CustomColor.greenColor
                        : CustomColor.redColor,
                  );
                })
              ],
            ),
            _recipientIdentityWidget(context),
            verticalSpace(Dimensions.heightSize),
            SendMoneyInputWithDropdown(
              controller: controller.amountController,
              hint: Strings.zero00,
              label: Strings.amount,
            ),
            _availableBalanceWidget(context),
          ],
        ),
      ),
    );
  }

  // Recipient identity card, shown once the email checks out — mirrors the
  // Agent Money Out verified-agent card so all transfer flows verify alike.
  Widget _recipientIdentityWidget(BuildContext context) {
    return Obx(() {
      // Read the message too so the card refreshes on every re-check.
      final _ = controller.checkUserMessage.value;
      final recipient = controller.existUser;
      if (!controller.isValidUser.value ||
          controller.copyInputController.text.isEmpty ||
          recipient == null) {
        return const SizedBox.shrink();
      }
      final double size = Dimensions.iconSizeLarge * 1.9;
      final bool hasName = recipient.fullname.trim().isNotEmpty;
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.heightSize),
        child: Container(
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
          decoration: BoxDecoration(
            color: Get.isDarkMode
                ? CustomColor.primaryBGDarkColor
                : CustomColor.whiteColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
            border: Border.all(
              color: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.08)
                  : CustomColor.borderLightColor,
            ),
          ),
          child: Row(
            children: [
              recipient.userImage.trim().isEmpty
                  ? Container(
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
                    )
                  : AppNetworkImage(
                      url: recipient.userImage,
                      width: size,
                      height: size,
                      shape: BoxShape.circle,
                      backgroundColor: CustomColor.kDarkBlue,
                    ),
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TitleHeading5Widget(
                      text: hasName
                          ? recipient.fullname
                          : controller.copyInputController.text,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                      fontWeight: FontWeight.w700,
                      fontSize: Dimensions.headingTextSize4,
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor
                          : CustomColor.primaryTextColor,
                    ),
                    if (hasName && recipient.email.trim().isNotEmpty)
                      TitleHeading5Widget(
                        text: recipient.email,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w500,
                        fontSize: Dimensions.headingTextSize6,
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor
                                .withValues(alpha: 0.6)
                            : CustomColor.primaryLightTextColor
                                .withValues(alpha: 0.55),
                      ),
                  ],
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
      );
    });
  }

  // Wallet balance from the send-money info response ("Available: X USD").
  Widget _availableBalanceWidget(BuildContext context) {
    return Obx(() {
      if (controller.baseCurrency.value.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.marginBetweenInputTitleAndBox),
        child: Align(
          alignment: Alignment.centerRight,
          child: TitleHeading5Widget(
            text:
                '${Get.find<LanguageController>().getTranslation(Strings.available)}: ${controller.availableBalance.toStringAsFixed(2)} ${controller.baseCurrency.value}',
            fontWeight: FontWeight.w500,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
          ),
        ),
      );
    });
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 4,
        bottom: Dimensions.marginSizeVertical,
      ),
      child: Obx(
        () => controller.isSendMoneyLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                buttonColor: controller.isValidUser.value &&
                        double.parse(controller
                                .remainingController.senderAmount.value) >
                            0 &&
                        double.parse(controller
                                .remainingController.senderAmount.value) <=
                            controller.dailyLimit.value &&
                        double.parse(controller
                                .remainingController.senderAmount.value) <=
                            controller.monthlyLimit.value
                    ? CustomColor.primaryLightColor
                    : CustomColor.primaryLightColor.withValues(alpha: 0.3),
                title: Strings.send,
                onPressed: () {
                  if (controller.isValidUser.value &&
                      double.parse(controller
                              .remainingController.senderAmount.value) >
                          0 &&
                      double.parse(controller
                              .remainingController.senderAmount.value) <=
                          controller.dailyLimit.value &&
                      double.parse(controller
                              .remainingController.senderAmount.value) <=
                          controller.monthlyLimit.value) {
                    // PIN is asked on the preview screen's final Confirm,
                    // right before the money actually moves.
                    Get.toNamed(Routes.sendMoneyPreviewScreen);
                  }
                }),
      ),
    );
  }

  LimitInformationWidget _limitInformation(BuildContext context) {
    return LimitInformationWidget(
      showDailyLimit: controller.dailyLimit.value == 0.0 ? false : true,
      showMonthlyLimit: controller.monthlyLimit.value == 0.0 ? false : true,
      transactionLimit:
          '${controller.limitMin.value} - ${controller.limitMax.value} ${controller.baseCurrency.value}',
      dailyLimit:
          '${controller.dailyLimit.value} ${controller.baseCurrency.value}',
      monthlyLimit:
          '${controller.monthlyLimit.value} ${controller.baseCurrency.value}',
      remainingMonthLimit:
          '${controller.remainingController.remainingMonthLyLimit.value} ${controller.baseCurrency.value}',
      remainingDailyLimit:
          '${controller.remainingController.remainingDailyLimit.value} ${controller.baseCurrency.value}',
    );
  }
}
