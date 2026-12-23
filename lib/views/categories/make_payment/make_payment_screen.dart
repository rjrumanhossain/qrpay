import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/custom_assets/assets.gen.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';

import '../../../controller/categories/make_payment/make_payment_controller.dart';
import '../../../controller/navbar/dashboard_controller.dart';
import '../../../language/language_controller.dart';
import '../../../language/strings.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/custom_style.dart';
import '../../../widgets/others/app_network_image.dart';
import '../../../widgets/others/congratulation_widget.dart';
import '../../../widgets/others/limit_information_widget.dart';
import '../../../widgets/others/limit_widget.dart';
import '../../../widgets/text_labels/custom_title_heading_widget.dart';
import '../../../widgets/text_labels/title_heading5_widget.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';
import 'copy_with_input_make_payment.dart';
import 'input_with_dropdown_make_payment.dart';

class MakePaymentScreen extends StatelessWidget {
  MakePaymentScreen({super.key});

  final controller = Get.put(MakePaymentController());
  final dashboardController = Get.find<DashBoardController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.makePayment),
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
                MakePaymentCopyInputWidget(
                  suffixIcon: Assets.icon.scan,
                  suffixColor: CustomColor.primaryLightColor,
                  onTap: () {
                    Get.toNamed(Routes.makePaymentQRCodeScreen);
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
            _merchantCard(context),
            verticalSpace(Dimensions.heightSize),
            MakePaymentInputWithDropdown(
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

  // Wise-style merchant summary card — appears once the merchant is validated
  // (via typing the email/mobile or scanning their QR). Shows the merchant
  // logo/avatar, name and identifier.
  Widget _merchantCard(BuildContext context) {
    return Obx(() {
      if (!controller.isValidUser.value) {
        return const SizedBox.shrink();
      }
      final merchant = controller.merchant.value;
      final identifier = controller.copyInputController.text;
      final name = (merchant != null && merchant.fullname.isNotEmpty)
          ? merchant.fullname
          : identifier;
      final subtitleParts = <String>[
        if (merchant != null && merchant.email.isNotEmpty && merchant.email != name)
          merchant.email
        else if (identifier.isNotEmpty && identifier != name)
          identifier,
      ];
      final subtitle = subtitleParts.join('  ·  ');

      return Padding(
        padding: EdgeInsets.only(top: Dimensions.marginSizeVertical),
        child: Container(
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
          decoration: BoxDecoration(
            color:
                Get.isDarkMode ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
            border: Border.all(
              color: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.08)
                  : CustomColor.borderLightColor,
            ),
          ),
          child: Row(
            children: [
              _merchantAvatar(merchant?.userImage ?? ''),
              horizontalSpace(Dimensions.widthSize * 1.3),
              Expanded(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    CustomTitleHeadingWidget(
                      text: name,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                      style: (Get.isDarkMode
                              ? CustomStyle.darkHeading4TextStyle
                              : CustomStyle.lightHeading4TextStyle)
                          .copyWith(
                        fontWeight: FontWeight.w700,
                        color: Get.isDarkMode
                            ? CustomColor.whiteColor
                            : CustomColor.primaryTextColor,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      verticalSpace(Dimensions.heightSize * 0.25),
                      TitleHeading5Widget(
                        text: subtitle,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w500,
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                            : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
                      ),
                    ],
                  ],
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 0.6),
              Icon(
                Icons.verified_rounded,
                size: Dimensions.iconSizeDefault * 1.25,
                color: CustomColor.greenColor,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _merchantAvatar(String imageUrl) {
    final size = Dimensions.iconSizeLarge * 2.0;
    if (imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: CustomColor.kDarkBlue,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.storefront_rounded,
          size: size * 0.5,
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

  // Wallet balance hint from the make-payment info response.
  Widget _availableBalanceWidget(BuildContext context) {
    return Obx(() {
      if (controller.baseCurrency.value.isEmpty) {
        return const SizedBox.shrink();
      }
      final balance = double.tryParse(
              controller.makePaymentInfoModel.data.userWallet.balance.toString()) ??
          0.0;
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.marginBetweenInputTitleAndBox),
        child: Align(
          alignment: Alignment.centerRight,
          child: TitleHeading5Widget(
            text:
                '${Get.find<LanguageController>().getTranslation(Strings.available)}: ${balance.toStringAsFixed(2)} ${controller.baseCurrency.value}',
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
        top: Dimensions.marginSizeVertical * 2,
        bottom: Dimensions.marginSizeVertical,
      ),
      child: Obx(
        () => controller.isSendMoneyLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                buttonColor: controller.isValidUser.value &&
                        double.parse(controller
                                .remainingController.senderAmount.value) <=
                            controller.dailyLimit.value &&
                        double.parse(controller
                                .remainingController.senderAmount.value) <=
                            controller.monthlyLimit.value
                    ? CustomColor.primaryLightColor
                    : CustomColor.primaryLightColor.withValues(alpha: 0.3),
                title: Strings.makePayment,
                onPressed: () {
                  if (controller.isValidUser.value &&
                      double.parse(controller
                              .remainingController.senderAmount.value) <=
                          controller.dailyLimit.value &&
                      double.parse(controller
                              .remainingController.senderAmount.value) <=
                          controller.monthlyLimit.value) {
                    Get.find<SetUpPinController>().showPinDialog(context,
                        onSuccess: () {
                      controller.makePaymentProcess().then(
                            (value) => StatusScreen.show(
                              // ignore: use_build_context_synchronously
                              context: context,
                              subTitle: controller
                                  .makePaymentModelData.message.success.first,
                              showAppName: false,
                              onPressed: () {
                                Get.offAllNamed(Routes.bottomNavBarScreen);
                              },
                            ),
                          );
                    });
                  }
                },
              ),
      ),
    );
  }
}
