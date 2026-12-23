import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../backend/model/common/common_success_model.dart';
import '../../../backend/utils/custom_loading_api.dart';
import '../../../backend/utils/custom_snackbar.dart';
import '../../../controller/navbar/dashboard_controller.dart';
import '../../../routes/routes.dart';
import '../../../utils/basic_screen_imports.dart';
import '../model/verify_pin_model.dart';
import '../service/pin_setup_service.dart';

class SetUpPinController extends GetxController {
  /// Resolved on every read: this controller is permanent while
  /// DashBoardController is recreated per login session — caching the
  /// instance here would keep serving the previous user's pin flags.
  DashBoardController get dashboardController => Get.find<DashBoardController>();
  // final appSettingsController = Get.find<AppSettingsController>();
  // final RxBool pinVerification = false.obs;

  @override
  void onInit() {
    // pinVerification.value = appSettingsController.appSettingsModel.data.appSettings.user.basicSettings.pinVerification;
    super.onInit();
  }

  final pinController = TextEditingController();
  final oldPinController = TextEditingController();
  final newPinController = TextEditingController();

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late PinVerifyModel _pinVerifyModel;
  PinVerifyModel get pinVerifyModel => _pinVerifyModel;

  Future<PinVerifyModel?> pinVerifyProcess(VoidCallback onSuccess) async {
    Map<String, dynamic> body = {
      "pin": pinController.text,
    };

    _isLoading.value = true;
    update();

    PinVerifyModel? value;
    try {
      value = await PinSetupServices.pinVerifyApi(body: body);
    } catch (e) {
      log.e(e);
    }

    if (value != null) {
      _pinVerifyModel = value;
      pinController.clear();
      oldPinController.clear();
      newPinController.clear();

      Get.close(1);
      onSuccess();

      CustomSnackBar.success(_pinVerifyModel.message.success.first);
    }
    // On failure (wrong PIN / server error) the API layer already showed the
    // error snackbar — keep the sheet open and clear the boxes for a retype.
    if (value == null) {
      pinController.clear();
    }

    _isLoading.value = false;
    update();
    return value;
  }

  ///---------

  late CommonSuccessModel _pinSetupModel;
  CommonSuccessModel get pinSetupModel => _pinSetupModel;

  Future<CommonSuccessModel?> pinSetupProcess() async {
    Map<String, dynamic> body = {
      // "pin": pinController.text,
      "pin_code": pinController.text,
      // "old_pin": oldPinController.text,
      // "new_pin": newPinController.text,
    };

    _isLoading.value = true;
    update();

    CommonSuccessModel? result;
    // calling  from api service
    await PinSetupServices.pinSetUpApi(body: body).then((value) async {
      if (value == null) return;
      result = value;
      _pinSetupModel = value;
      pinController.clear();
      oldPinController.clear();
      newPinController.clear();

      // The PIN now exists — reflect it immediately (don't wait for the
      // dashboard poll) and return to whatever screen required the PIN.
      // closeOverlays: the success snackbar is open, and a plain Get.back()
      // would dismiss it instead of popping this route.
      dashboardController.pinStatus.value = true;
      Get.back(closeOverlays: true);

      _isLoading.value = false;
      update();
    }).catchError((onError) {
      log.e(onError);
    });
    _isLoading.value = false;
    update();
    return result;
  }

  ///---------

  late CommonSuccessModel _pinUpdateModel;
  CommonSuccessModel get pinUpdateModel => _pinUpdateModel;

  Future<CommonSuccessModel> pinUpdateProcess() async {
    Map<String, dynamic> body = {
      // "pin": pinController.text,
      // "pin_code": pinController.text,
      "old_pin": oldPinController.text,
      "new_pin": newPinController.text,
    };

    _isLoading.value = true;
    update();

    // calling  from api service
    await PinSetupServices.pinUpdateApi(body: body).then((value) async {
      _pinUpdateModel = value!;

      pinController.clear();
      oldPinController.clear();
      newPinController.clear();

      _isLoading.value = false;
      update();
    }).catchError((onError) {
      log.e(onError);
      _isLoading.value = false;
    });
    update();
    return _pinUpdateModel;
  }




  /// Wise-style transaction authorization sheet: 4-digit obscured PIN boxes,
  /// auto-submits when the last digit is entered. Skipped entirely when the
  /// admin panel has PIN verification turned off.
  void showPinDialog(BuildContext context, {required VoidCallback onSuccess}) {
    debugPrint(
        "Checking Dialog is enable : ${dashboardController.pinVerification.value}");
    if (!dashboardController.pinVerification.value) {
      onSuccess();
      return;
    }

    // No PIN configured yet: asking for one is pointless (the backend will
    // reject the transaction anyway) — tell the user why and take them
    // straight to the Setup PIN screen. The transaction stays blocked until
    // a PIN exists.
    if (!dashboardController.pinStatus.value) {
      CustomSnackBar.error(Strings.pinSetupRequiredMsg.translation);
      if (Get.currentRoute != Routes.pinSetupScreen) {
        Get.toNamed(Routes.pinSetupScreen);
      }
      return;
    }

    pinController.clear();
    final bool isDark = Get.isDarkMode;

    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor:
          isDark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radius * 2.5),
        ),
      ),
      Builder(
        builder: (sheetContext) => Padding(
          // Lift the sheet above the numeric keyboard.
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.paddingHorizontalSize,
                vertical: Dimensions.heightSize,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    width: Dimensions.widthSize * 4,
                    height: Dimensions.heightSize * 0.45,
                    decoration: BoxDecoration(
                      color: (isDark
                              ? CustomColor.primaryDarkTextColor
                              : CustomColor.primaryLightTextColor)
                          .withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                    ),
                  ),
                  verticalSpace(Dimensions.heightSize * 1.6),

                  // Lock chip
                  Container(
                    width: Dimensions.iconSizeLarge * 2.2,
                    height: Dimensions.iconSizeLarge * 2.2,
                    decoration: const BoxDecoration(
                      color: CustomColor.kDarkBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      color: CustomColor.primaryLightColor,
                      size: Dimensions.iconSizeLarge,
                    ),
                  ),
                  verticalSpace(Dimensions.heightSize * 1.2),

                  Text(
                    Strings.enterYourPinToContinue.translation,
                    textAlign: TextAlign.center,
                    style: CustomStyle.lightHeading3TextStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? CustomColor.whiteColor
                          : CustomColor.primaryTextColor,
                    ),
                  ),
                  verticalSpace(Dimensions.heightSize * 0.5),
                  Text(
                    Strings.fourDigitPinHint.translation,
                    textAlign: TextAlign.center,
                    style: CustomStyle.lightHeading4TextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      color: (isDark
                              ? CustomColor.primaryDarkTextColor
                              : CustomColor.primaryLightTextColor)
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  verticalSpace(Dimensions.heightSize * 1.6),

                  // 4-digit obscured PIN boxes
                  SizedBox(
                    width: Dimensions.widthSize * 24,
                    child: PinCodeTextField(
                      appContext: sheetContext,
                      controller: pinController,
                      // The controller outlives the sheet (it belongs to this
                      // GetX controller) — pin_code_fields must NOT dispose it,
                      // or reopening the sheet crashes with
                      // "TextEditingController was used after being disposed".
                      autoDisposeControllers: false,
                      length: 4,
                      autoFocus: true,
                      obscureText: true,
                      obscuringCharacter: '●',
                      blinkWhenObscuring: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      animationType: AnimationType.scale,
                      cursorColor: CustomColor.primaryLightColor,
                      textStyle: CustomStyle.lightHeading2TextStyle.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? CustomColor.whiteColor
                            : CustomColor.primaryTextColor,
                      ),
                      mainAxisAlignment: MainAxisAlignment.center,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius:
                            BorderRadius.circular(Dimensions.radius * 1.4),
                        fieldHeight: Dimensions.heightSize * 4,
                        fieldWidth: Dimensions.widthSize * 4,
                        fieldOuterPadding: EdgeInsets.symmetric(
                          horizontal: Dimensions.widthSize * 0.45,
                        ),
                        borderWidth: 2,
                        activeColor: CustomColor.primaryLightColor,
                        selectedColor: CustomColor.primaryLightColor,
                        inactiveColor: isDark
                            ? CustomColor.primaryDarkTextColor
                                .withValues(alpha: 0.25)
                            : CustomColor.borderLightColor,
                        errorBorderColor: CustomColor.redColor,
                        activeFillColor: CustomColor.transparent,
                        selectedFillColor: CustomColor.transparent,
                        inactiveFillColor: CustomColor.transparent,
                      ),
                      onChanged: (_) {},
                      onCompleted: (_) {
                        if (!isLoading) pinVerifyProcess(onSuccess);
                      },
                    ),
                  ),
                  verticalSpace(Dimensions.heightSize),

                  Obx(
                    () => isLoading
                        ? const CustomLoadingAPI()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PrimaryButton(
                                title: Strings.submit,
                                onPressed: () {
                                  if (pinController.text.length == 4) {
                                    pinVerifyProcess(onSuccess);
                                  }
                                },
                              ),
                              verticalSpace(Dimensions.heightSize * 0.6),
                              TextButton(
                                onPressed: () => Get.back(),
                                child: Text(
                                  Strings.cancel.translation,
                                  style: CustomStyle.lightHeading4TextStyle
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? CustomColor.primaryDarkTextColor
                                        : CustomColor.primaryLightTextColor
                                            .withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  verticalSpace(Dimensions.heightSize * 0.5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Pin status and verification check
  void pinVerificationCheck({required VoidCallback onChecked}) {
    if(!dashboardController.pinStatus.value && dashboardController.pinVerification.value){
      Get.toNamed(Routes.pinSetupScreen);
    }else{
      debugPrint("CHECKED");
      onChecked();
    }
  }
}

