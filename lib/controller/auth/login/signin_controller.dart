import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/model/common/common_success_model.dart';

import '../../../backend/local_storage/local_storage.dart';
import '../../../backend/model/auth/login/login_model.dart';
import '../../../backend/services/api_endpoint.dart';
import '../../../backend/services/api_services.dart' hide log;
import '../../../backend/utils/request_process.dart';
import '../../../routes/routes.dart';
import '../../app_settings/app_settings_controller.dart';
import '../registration/kyc_form_controller.dart';

class SignInController extends GetxController {
  final emailController = TextEditingController();
  final emailForgotController = TextEditingController();
  final passwordController = TextEditingController();
  final countryController = TextEditingController();

  final phoneNumberController = TextEditingController();

  final phoneNumberForgotController = TextEditingController();
  final isPhoneAuth = Get.find<AppSettingsController>().isPhoneAuth.value;

  RxString selectedPhoneCode = '+1'.obs;

  // RxString get selectedPhoneCode => Get.find<BasicDataController>().countryCode;

  

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  RxString countryCode = LocalStorages.getCountryCode()!.obs;
  RxString verify = ''.obs;
  RxInt resendAuthToken = 0.obs;
  RxInt twoFaStatus = 0.obs;
  RxInt twoFaVerified = 0.obs;
  RxBool isEmailVerification = true.obs;

  final _isSendOTPLoading = false.obs;

  bool get isSendOTPLoading => _isSendOTPLoading.value;

  //! Send OTP Email Process
  late CommonSuccessModel _sendOTPEmailModel;

  CommonSuccessModel get sendOTPEmailModel => _sendOTPEmailModel;

  Future<CommonSuccessModel> sendOTPEmailProcess() async {
    _isSendOTPLoading.value = true;
    update();

    Map<String, dynamic> inputBody = {};
    // calling login api from api service
    await ApiServices.sendOTPEmailApi(body: inputBody)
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

  //!loading api
  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  late LoginModel _loginModel;

  LoginModel get loginModel => _loginModel;

  // Login process function
  Future<LoginModel> loginProcess() async {
    _isLoading.value = true;
    update();

    // Map<String, dynamic> inputBody = {
    //   'email': emailController.text,
    //   'password': passwordController.text,
    // };

    Map<String, dynamic> inputBody = {
      'login_type': selectedLogInID.value == 0 ? 'Email' : 'Phone',
      'credentials': selectedLogInID.value == 0
          ? emailController.text
          : phoneNumberController.text,
      // Backend stores mobile codes without the '+' prefix.
      'mobile_code': selectedPhoneCode.value.replaceAll('+', ''),
      'password': passwordController.text,
    };

    // Email login also uses the `credentials` field (per the login API);
    // the old `email` key is rejected with "credentials field is required".
    Map<String, dynamic> emailInputBody = {
      'login_type': 'Email',
      'credentials': emailController.text,
      'password': passwordController.text,
    };

    // calling login api from api service
    await ApiServices.loginApi(body: isPhoneAuth ? inputBody : emailInputBody)
        .then((value) {
          _loginModel = value!;

          debugPrint("Email Verified => Login Process");

          twoFaStatus.value = _loginModel.data.user.twoFactorStatus;
          twoFaVerified.value = _loginModel.data.user.twoFactorVerified;

          if (_loginModel.data.user.emailVerified == 0) {
            isEmailVerification.value = false;
            LocalStorages.saveToken(token: loginModel.data.token.toString());
            _goToEmailVerification();
          } 
          
          else if (_loginModel.data.user.smsVerified == 0) {
   
            LocalStorages.saveToken(token: loginModel.data.token.toString());
            _goToPhoneVerification();
          } 
          
          else {
            _goToSavedUser(_loginModel);
            if (twoFaStatus.value == 1 && twoFaVerified.value == 0) {
              Get.toNamed(Routes.otp2FaScreen);
            } else {
              LocalStorages.isLoginSuccess(isLoggedIn: true);
              LocalStorages.isLoggedIn();
              update();
              Get.offAllNamed(Routes.bottomNavBarScreen);
            }
          }

          // if (_loginModel.data.user.emailVerified == 0) {
          //   isEmailVerification.value = false;

          //   LocalStorages.saveToken(token: loginModel.data.token.toString());

          //   _goToEmailVerification(_loginModel);
          // } else {
          //   _goToSavedUser(_loginModel);

          //   /// this is for 2fa check
          //   if (twoFaStatus.value == 1 && twoFaVerified.value == 0) {
          //     Get.toNamed(Routes.otp2FaScreen);
          //   } else {
          //     LocalStorages.isLoginSuccess(isLoggedIn: true);
          //     LocalStorages.isLoggedIn();
          //     update();
          //     Get.offAllNamed(Routes.bottomNavBarScreen);
          //   }
          // }

          _isLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isLoading.value = false;
    update();
    return _loginModel;
  }

  final _isLoading2 = false.obs;

  bool get isLoading2 => _isLoading2.value;

  //! Forget Password Email Process
  late CommonSuccessModel _verifyEmailModel;

  CommonSuccessModel get verifyEmailModel => _verifyEmailModel;

  // Verify email process function
  Future<CommonSuccessModel> verifyEmailProcess({
    required String otpCode,
  }) async {
    _isLoading2.value = true;
    update();

    Map<String, dynamic> inputBody = {'code': otpCode};

    await ApiServices.verifyEmailApi(body: inputBody)
        .then((value) {
          _verifyEmailModel = value!;

          _isLoading2.value = false;
          update();

          /// this is for 2fa check
          if (twoFaStatus.value == 1 && twoFaVerified.value == 0) {
            debugPrint("1 : 0");
            debugPrint("1 : 0");
            debugPrint("1 : 0");
            debugPrint("1 : 0");
            Get.toNamed(Routes.otp2FaScreen);
          } else {
            LocalStorages.isLoginSuccess(isLoggedIn: true);
            LocalStorages.isLoggedIn();
            update();
            Get.offAllNamed(Routes.bottomNavBarScreen);
          }
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isLoading2.value = false;
    update();
    return _verifyEmailModel;
  }

  final _isSendForgotOTPLoading = false.obs;

  bool get isSendForgotOTPLoading => _isSendForgotOTPLoading.value;

  //! Send OTP Email Process
  late CommonSuccessModel _sendForgotOTPEmailModel;

  CommonSuccessModel get sendForgotOTPEmailModel => _sendForgotOTPEmailModel;

  Future<CommonSuccessModel> sendForgotOTPEmailProcess() async {
    _isSendForgotOTPLoading.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'type': selectedLogInID.value == 0 ? 'Email' : 'Phone',
      'credentials': selectedLogInID.value == 0
          ? emailForgotController.text
          : phoneNumberForgotController.text,
      'mobile_code': selectedPhoneCode.value.replaceAll('+', ''),
    };

    Map<String, dynamic> emailInputBody = {
      'type': 'Email',
      'email': emailForgotController.text,
    };

    await ApiServices.sendForgotOTPEmailApi(
          body: isPhoneAuth ? inputBody : emailInputBody,
        )
        .then((value) {
          _sendForgotOTPEmailModel = value!;

          if (isPhoneAuth) {
            if (selectedLogInID.value == 0) {
              Get.toNamed(Routes.resetOtpScreen);
            } else {
              Get.toNamed(Routes.resetPasswordPhoneScreen);
            }
          } else {
            Get.toNamed(Routes.resetOtpScreen);
          }

          _isSendForgotOTPLoading.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isSendForgotOTPLoading.value = false;
    update();
    return _sendForgotOTPEmailModel;
  }

  //! Forget Password Email Process
  late CommonSuccessModel _verifyForgotEmailModel;

  CommonSuccessModel get verifyForgotEmailModel => _verifyForgotEmailModel;

  // Verify email process function
  Future<CommonSuccessModel> verifyForgotEmailProcess({
    required String otpCode,
  }) async {
    _isLoading2.value = true;
    update();

    Map<String, dynamic> inputBody = {
      'code': otpCode,
      'email': emailForgotController.text,
    };

    await ApiServices.verifyForgotEmailApi(body: inputBody)
        .then((value) {
          _verifyForgotEmailModel = value!;
          Get.offAllNamed(
            Routes.resetPasswordScreen,
            arguments: {'otp': otpCode, 'email': emailForgotController.text},
          );
          _isLoading2.value = false;
          update();
        })
        .catchError((onError) {
          log.e(onError);
        });

    _isLoading2.value = false;
    update();
    return _verifyForgotEmailModel;
  }

  RxBool isVerifyCode = false.obs;
  RxBool isSMSVerification = true.obs;

  void _goToSavedUser(LoginModel loginModel) {
    LocalStorages.saveToken(token: loginModel.data.token.toString());
    LocalStorages.saveId(id: loginModel.data.user.id.toString());
  }

  void _goToEmailVerification() {
    sendOTPEmailProcess();
    Get.toNamed(Routes.emailVerificationScreen);
  }

  void goToForgotEmailVerification() {
    sendForgotOTPEmailProcess();
  }

  void onPressedSignUP() {
    Get.toNamed(Routes.registrationScreen);
  }

  final _isSmsOtpLoading = false.obs;
  bool get isSmsOtpLoading => _isSmsOtpLoading.value;

  late CommonSuccessModel _commonSuccessModel;
  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;
  Future<CommonSuccessModel?> smsOtpProcess() async {
    Map<String, dynamic> inputBody = {};

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.sendOTPSmsURL,
      isLoading: _isSmsOtpLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        _commonSuccessModel = value!;
      },
    );
  }

  final _isVerifyPhoneOtpLoading = false.obs;
  bool get isVerifyPhoneOtpLoading => _isVerifyPhoneOtpLoading.value;

  Future<CommonSuccessModel?> verifyPhoneOtpProcess(String code) async {
    Map<String, dynamic> inputBody = {'code': code};

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.verifyPhoneOTPURL,
      isLoading: _isVerifyPhoneOtpLoading,
      method: HttpMethod.POST,
      body: inputBody,
      onSuccess: (value) {
        LocalStorages.isLoginSuccess(isLoggedIn: true);
        LocalStorages.isLoggedIn();
        update();
        Get.offAllNamed(Routes.waitForApprovalScreen);
        _commonSuccessModel = value!;
      },
    );
  }

  void _goToPhoneVerification() {
    smsOtpProcess();
    Get.toNamed(Routes.phoneVerificationScreen);
  }

  List<String> logInTypeList = ['Phone', 'Email'];

  // Default to the familiar email form; the dropdown switches to Phone.
  RxString selectedLogInType = 'Email'.obs;
  RxInt selectedLogInID = 0.obs;
}
