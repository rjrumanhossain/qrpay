import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/controller/categories/agent_moneyout/agent_moneyout_controller.dart';
import 'package:qrpay/custom_assets/assets.gen.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';

import '../../../language/language_controller.dart';
import '../../../language/strings.dart';
import '../../../widgets/inputs/agent_input_field_widget.dart';
import '../../../widgets/inputs/agent_money_out_input.dart';
import '../../../widgets/others/limit_information_widget.dart';
import '../../../widgets/others/limit_widget.dart';
import '../../../widgets/text_labels/title_heading5_widget.dart';

class AgentMoneyOutScreen extends StatelessWidget {
  AgentMoneyOutScreen({super.key});

  final controller = Get.put(AgentMoneyOutController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.agentMoneyOut),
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
                AgentInputFieldWidget(
                  suffixIcon: Assets.icon.scan,
                  suffixColor: CustomColor.whiteColor,
                  onTap: () {
                    Get.toNamed(Routes.qRCodeAgentMoneyOutScreen);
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
            _agentIdentityWidget(context),
            verticalSpace(Dimensions.heightSize),
            AgentMoneyOutInputWithDropdown(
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

  // Agent identity card, shown once the agent is verified. The check-agent
  // response only carries the agent email, so we surface that with a verified
  // badge (no name/image field is returned by the API).
  Widget _agentIdentityWidget(BuildContext context) {
    return Obx(() {
      if (!controller.isValidUser.value ||
          controller.copyInputController.text.isEmpty) {
        return const SizedBox.shrink();
      }
      final size = Dimensions.iconSizeLarge * 1.9;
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
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: TitleHeading5Widget(
                  text: controller.copyInputController.text,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w700,
                  fontSize: Dimensions.headingTextSize4,
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor
                      : CustomColor.primaryTextColor,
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

  // Wallet balance from the money-out info response ("Available: X USD").
  Widget _availableBalanceWidget(BuildContext context) {
    return Obx(() {
      if (controller.baseCurrency.value.isEmpty) {
        return const SizedBox.shrink();
      }
      final wallet = controller.agentMoneyOutInfoModel.data.userWallet;
      final balance = wallet.balance.toDouble();
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.marginBetweenInputTitleAndBox),
        child: Align(
          alignment: Alignment.centerRight,
          child: TitleHeading5Widget(
            text:
                '${Get.find<LanguageController>().getTranslation(Strings.available)}: ${balance.toStringAsFixed(2)} ${wallet.currency}',
            fontWeight: FontWeight.w500,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
          ),
        ),
      );
    });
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

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 1,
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
                    Get.toNamed(Routes.agentMoneyScreenPreviewScreen);
                  }
                },
              ),
      ),
    );
  }
}
