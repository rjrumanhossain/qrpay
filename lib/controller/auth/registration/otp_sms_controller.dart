import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/routes/routes.dart';
import '../../../backend/model/common/common_success_model.dart';
import '../../../backend/services/api_endpoint.dart';
import '../../../backend/utils/request_process.dart';
import 'kyc_form_controller.dart';
import 'registration_controller.dart';


class OtpSmsController extends GetxController {
  final basicDataController = Get.put(BasicDataController());
  final signupController = Get.put(RegistrationController());
  final smsOtpInputController = TextEditingController();

  bool hasError = false;
  RxString currentText = "".obs; 
   

  
   
   
     
  void changeCurrentText(value) {
    currentText.value = value;
  }

  @override
  void dispose() {
    timer?.cancel();
    smsOtpInputController.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    timerInit();
    super.onInit();
  }

  final _isVerifyCode = false.obs;

  bool get isVerifyCode => _isVerifyCode.value;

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
      apiEndpoint: ApiEndpoint.resendRegisterPhoneOTPURL,
      isLoading: _isResendLoading,
      method: HttpMethod.POST,
      isBasic: true,
      showSuccessMessage: true,
      body: {
        'mobile_code': signupController.selectedPhoneCode.value.replaceAll(
          '+',
          '',
        ),
        'mobile': signupController.phoneNumberController.text,
      },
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
