import 'dart:async';

import 'package:qrpay/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../backend/model/common/common_success_model.dart';
import '../../../backend/services/api_endpoint.dart';
import '../../../backend/utils/request_process.dart';
import 'kyc_form_controller.dart';
import 'registration_controller.dart';

class EmailOtpController extends GetxController {
  final basicDataController = Get.put(BasicDataController());
  final signupController = Get.put(RegistrationController());
  final emailOtpInputController = TextEditingController();

  bool hasError = false;
  RxString currentText = "".obs;

  void changeCurrentText(value) {
    currentText.value = value;
  }

  @override
  void dispose() {
    timer?.cancel();
    emailOtpInputController.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    // connectivityController.getConnectivity();

    timerInit();
    super.onInit();
  }

  final _isVerifyCode = false.obs;

  bool get isVerifyCode => _isVerifyCode.value;

  // void verifyOTP({
  //   required BuildContext context,
  //   required String verificationId,
  //   required String userOTP,
  // }) async {
  //   _isVerifyCode.value = true;
  //   try {
  //     PhoneAuthCredential credential = PhoneAuthProvider.credential(
  //       verificationId: verificationId,
  //       smsCode: userOTP,
  //     );
  //     await FirebaseAuth.instance.signInWithCredential(credential);
  //     basicDataController.getBasicData();
  //     Get.toNamed(Routes.kycFromScreen);
  //     _isVerifyCode.value = false;
  //   } on FirebaseAuthException {
  //     _isVerifyCode.value = false;
  //     CustomSnackBar.error(Strings.theCodeisNotValid.tr);
  //   }
  // }

//timer widget
  void timerInit() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining.value != 0) {
        secondsRemaining.value--;
      } else {
        enableResend.value = true;
      }
    });
  }

  RxInt secondsRemaining = 59.obs;
  RxInt minuteRemaining = 00.obs;
  RxBool enableResend = false.obs;
  Timer? timer;

  final _isResendLoading = false.obs;

  bool get isResendLoading => _isResendLoading.value;

  void resendCode() {
    RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.resendRegisterEmailOTPURL,
      isLoading: _isResendLoading,
      method: HttpMethod.POST,
      isBasic: true,
      showSuccessMessage: true,
      body: {'email': signupController.emailController.text},
      onSuccess: (value) {
        secondsRemaining.value = 59;
        enableResend.value = false;
      },
    );
  }

  void onPressedSigninOtpSubmit() {
    Get.toNamed(Routes.kycFromScreen);
  }
}
