import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/model/auth/registation/check_register_user_model.dart';
import 'package:qrpay/controller/auth/registration/kyc_form_controller.dart';
import 'package:qrpay/routes/routes.dart';

import '../../../backend/local_storage/local_storage.dart';
import '../../../backend/model/common/common_success_model.dart';
import '../../../backend/services/api_services.dart';
import '../../../backend/utils/logger.dart';
import '../../app_settings/app_settings_controller.dart';

final log = logger(RegistrationController);

class RegistrationController extends GetxController {
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final isPhoneAuth = Get.find<AppSettingsController>().isPhoneAuth.value;

  RxString get selectedPhoneCode => Get.find<BasicDataController>().countryCode;


  @override
  void dispose() {
    emailController.dispose();

    super.dispose();
  }

  RxString countryCode = "".obs;

  @override
  void onInit() {
    countryCode.value = LocalStorages.getCountryCode()!;

    super.onInit();
  }

  RxString verify = ''.obs;
  RxInt resendAuthToken = 0.obs;

  void onTapContinue() {
    Get.toNamed(Routes.emailOtpScreen);
  }

  void onPressedSignIn() {
    Get.toNamed(Routes.signInScreen);
  }

  File? fronImage;
  File? backImage;

  //end kyc form

  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  late CheckRegisterUserModel _checkRegisterUserModel;

  CheckRegisterUserModel get checkRegisterUserModel => _checkRegisterUserModel;

  // check Exist User Process process function
  Future<CheckRegisterUserModel> checkExistUserProcess() async {
    _isLoading.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'register_type': selectedRegID.value == 0 ? 'Email' : 'Phone',
      'credentials': selectedRegID.value == 0
          ? emailController.text
          : phoneNumberController.text,
      'mobile_code': selectedPhoneCode.value,
    };

    Map<String, dynamic> emailInputBody = {
      'register_type': 'Email',
      'email': emailController.text,
    };

    await ApiServices.checkRegisterApi(
          body: isPhoneAuth ? inputBody : emailInputBody,
        )
        .then((value) {
          _checkRegisterUserModel = value!;
          if (isPhoneAuth) {
            if (selectedRegID.value == 0) {
              if (LocalStorages.isEmailVerification()) {
                Get.toNamed(Routes.emailOtpScreen);
                sendOTPEmailProcess();
              } else {
                Get.toNamed(Routes.kycFromScreen);
              }
            } else {
              if (LocalStorages.isSmsVerification()) {
                Get.toNamed(Routes.smsOtpScreen);
                sendOTPEmailProcess();
              } else {
                Get.find<BasicDataController>()
                    .applyPhoneRegistrationPrefill();
                Get.toNamed(Routes.kycFromScreen);
              }
            }
          } else {
            if (LocalStorages.isEmailVerification()) {
              Get.toNamed(Routes.emailOtpScreen);
              sendOTPEmailProcess();
            } else {
              // LocalStorages.saveId(
              //   id: _checkRegisterUserModel.data.user.id.toString(),
              // );
              Get.toNamed(Routes.kycFromScreen);
            }
          }

          _isLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isLoading.value = false;
    update();
    return _checkRegisterUserModel;
  }

  final isVerifyCode = false.obs;

  final _isSendOTPLoading = false.obs;

  bool get isSendOTPLoading => _isSendOTPLoading.value;

  late CommonSuccessModel _sendOTPEmailModel;

  CommonSuccessModel get sendOTPEmailModel => _sendOTPEmailModel;

  Future<CommonSuccessModel> sendOTPEmailProcess() async {
    _isSendOTPLoading.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'register_type': selectedRegID.value == 0 ? 'Email' : 'Phone',
      'credentials': selectedRegID.value == 0
          ? emailController.text
          : phoneNumberController.text,
      'mobile_code': selectedPhoneCode.value,
      'agree': '1',
    };

    Map<String, dynamic> emailInputBody = {
      'register_type': 'Email',
      'email': emailController.text,
      'agree': '1',
    };

    await ApiServices.sendRegisterOTPEmailApi(
          body: isPhoneAuth ? inputBody : emailInputBody,
        )
        .then((value) {
          _sendOTPEmailModel = value!;

          _isSendOTPLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isSendOTPLoading.value = false;
    update();
    return _sendOTPEmailModel;
  }

  // final _isSendOTPLoading = false.obs;

  // bool get isSendOTPLoading => _isSendOTPLoading.value;

  // //! Send OTP Email Process
  // late CommonSuccessModel _sendOTPEmailModel;

  // CommonSuccessModel get sendOTPEmailModel => _sendOTPEmailModel;

  // Future<CommonSuccessModel> sendOTPEmailProcess(
  //     {required String email}) async {
  //   _isSendOTPLoading.value = true;
  //   update();

  //   Map<String, dynamic> inputBody = {
  //     'email': email,
  //     'agree': '1',
  //   };

  //   await ApiServices.sendRegisterOTPEmailApi(body: inputBody).then((value) {
  //     _sendOTPEmailModel = value!;

  //     _isSendOTPLoading.value = false;
  //     update();
  //   }).catchError((onError) {
  //     log.e(onError);
  //   });

  //   _isSendOTPLoading.value = false;
  //   update();
  //   return _sendOTPEmailModel;
  // }

  final _isLoading2 = false.obs;

  bool get isLoading2 => _isLoading2.value;

  late CommonSuccessModel _verifyEmailModel;

  CommonSuccessModel get verifyEmailModel => _verifyEmailModel;

  // Verify email process function
  Future<CommonSuccessModel> verifyEmailProcess({
    required String otpCode,
  }) async {
    _isLoading2.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'email': emailController.text,
      'code': otpCode,
    };

    await ApiServices.verifyRegisterEmailApi(body: inputBody)
        .then((value) {
          _verifyEmailModel = value!;
          _isLoading2.value = false;

          update();
          Get.toNamed(Routes.kycFromScreen);
        })
        .catchError((onError) {
          _isLoading2.value = false;
          log.e(onError);
        });

    _isLoading2.value = false;
    update();
    return _verifyEmailModel;
  }

  // For Sms section
  late CommonSuccessModel _verifyPhoneModel;

  CommonSuccessModel get verifyPhoneModel => _verifyPhoneModel;

  Future<CommonSuccessModel> verifyPhoneOtpProcess({
    required String otpCode,
  }) async {
    _isLoading2.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'mobile': phoneNumberController.text,
      'code': otpCode,
      'mobile_code': selectedPhoneCode.value,
    };

    await ApiServices.verifyRegisterPhoneApi(body: inputBody)
        .then((value) {
          _verifyPhoneModel = value!;
          _isLoading2.value = false;

          update();
          Get.find<BasicDataController>().applyPhoneRegistrationPrefill();
          Get.toNamed(Routes.kycFromScreen);
        })
        .catchError((onError) {
          _isLoading2.value = false;
          log.e(onError);
        });

    _isLoading2.value = false;
    update();
    return _verifyPhoneModel;
  }

  List<String> logInTypeList = ['Phone', 'Email'];

  // Default to the familiar email form; the dropdown switches to Phone.
  RxString selectedLogInType = 'Email'.obs;
  RxInt selectedRegID = 0.obs;
}
