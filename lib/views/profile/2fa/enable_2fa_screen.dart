import 'package:flutter/services.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';

import '/language/language_controller.dart';
import '/widgets/appbar/appbar_widget.dart';
import '../../../backend/utils/custom_loading_api.dart';
import '../../../backend/utils/custom_snackbar.dart';
import '../../../controller/profile/twoFa/enable_twofa_controller.dart';
import '../../../utils/basic_screen_imports.dart';
import '../../../widgets/text_labels/title_subtitle_widget.dart';

class Enable2FaScreen extends StatelessWidget {
  Enable2FaScreen({super.key});

  final controller = Get.put(TwoFaController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(
        text: "",
      ),
      body: Obx(
        () => controller.isLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return Column(
      mainAxisAlignment: mainStart,
      children: [
        _titleSubTitleWidget(context),
        _qrCodeWidget(context),
        _qrSecret(),
        _enableButtonWidget(context),
      ],
    ).paddingSymmetric(horizontal: Dimensions.marginSizeHorizontal * 0.8);
  }

  Padding _enableButtonWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.marginSizeVertical * 0.3),
      child: Obx(
        () => controller.isSubmitLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: controller.status.value == 0
                    ? Strings.enable
                    : Strings.disable,
                onPressed: () {
                  if (controller.status.value == 0) {
                    // Verify the authenticator code first — enabling blind
                    // would lock the user out at the next login.
                    _openVerifySheet(context);
                  } else {
                    controller.twoFaSubmitApiProcess();
                  }
                },
              ),
      ),
    );
  }

  // Bottom sheet: enter the 6-digit code from the authenticator app;
  // 2FA turns on only after the code verifies.
  void _openVerifySheet(BuildContext context) {
    controller.otpController.clear();
    final bool dark = Get.isDarkMode;
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: dark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radius * 2.2),
          ),
        ),
        padding: EdgeInsets.only(
          top: Dimensions.heightSize * 0.8,
          left: Dimensions.paddingSize * 0.9,
          right: Dimensions.paddingSize * 0.9,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              Dimensions.paddingSize * 0.9,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossStart,
            children: [
              Center(
                child: Container(
                  width: Dimensions.widthSize * 4,
                  height: Dimensions.heightSize * 0.5,
                  decoration: BoxDecoration(
                    color: dark
                        ? CustomColor.whiteColor.withValues(alpha: 0.2)
                        : CustomColor.borderLightColor,
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                  ),
                ),
              ),
              verticalSpace(Dimensions.heightSize),
              TitleHeading3Widget(
                text: Strings.verifyOTP,
                fontWeight: FontWeight.w700,
              ),
              verticalSpace(Dimensions.heightSize * 0.4),
              TitleHeading4Widget(
                text: Strings.twoFaOtpVerifyHint,
                fontWeight: FontWeight.w500,
                color: dark
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
              ),
              verticalSpace(Dimensions.heightSize),
              PrimaryInputWidget(
                controller: controller.otpController,
                hint: Strings.verificationCode,
                label: Strings.verificationCode,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
              ),
              verticalSpace(Dimensions.heightSize * 1.2),
              Obx(
                () => controller.isVerifyLoading
                    ? const CustomLoadingAPI()
                    : PrimaryButton(
                        title: Strings.enable,
                        onPressed: () {
                          if (controller.otpController.text.trim().length <
                              6) {
                            CustomSnackBar.error(
                              Get.find<LanguageController>().getTranslation(
                                Strings.pleaseFillOutTheField,
                              ),
                            );
                            return;
                          }
                          controller.verifyAndEnableProcess();
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  TitleSubTitleWidget _titleSubTitleWidget(BuildContext context) {
    return TitleSubTitleWidget(
      title: Strings.enable2FASecurity,
      subtitle: controller.alert.value,
      crossAxisAlignment: crossCenter,
    );
  }

  Container _qrCodeWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.75),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.whiteColor.withValues(alpha: 0.05)
            : CustomColor.whiteColor,
        border: Border.all(
          color: CustomColor.borderLightColor,
        ),
        borderRadius: BorderRadius.circular(
          Dimensions.radius * 1.6,
        ),
      ),
      margin: EdgeInsets.all(Dimensions.paddingSize * 0.4),
      child: AppNetworkImage(
        url: controller.qrCode.value,
        width: Dimensions.widthSize * 20,
        height: Dimensions.widthSize * 20,
        fit: BoxFit.contain,
      ).paddingOnly(bottom: Dimensions.marginSizeVertical * 0.5),
    );
  }

  Column _qrSecret() {
    return Column(
      children: [
        PrimaryInputWidget(
          hint: "",
          readOnly: true,
          paddings: EdgeInsets.only(
            left: Dimensions.widthSize,
            right: Dimensions.widthSize,
            // top: Dimensions.heightSize,
          ),
          controller: controller.qrSecretController,
          suffixIcon: InkWell(
            onTap: () {
              Clipboard.setData(
                      ClipboardData(text: controller.qrSecretController.text))
                  .then((_) {
                CustomSnackBar.success(Get.find<LanguageController>()
                    .getTranslation(Strings.addressCopyTo));
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: Dimensions.paddingSize * 0.8,
                horizontal: Dimensions.paddingSize * 0.5,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
                color: CustomColor.kDarkBlue,
              ),
              child: Icon(
                Icons.copy,
                color: CustomColor.primaryLightColor,
              ),
            ),
          ),
          label: Strings.address,
        ),
        verticalSpace(Dimensions.paddingVerticalSize * 0.5)
      ],
    );
  }
}
