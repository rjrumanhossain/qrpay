import 'package:google_fonts/google_fonts.dart';
import 'package:qrpay/backend/model/auth/registation/basic_data_model.dart';
import 'package:qrpay/widgets/others/glass_widget.dart';

import '../../../backend/local_storage/local_storage.dart';
import '../../../backend/utils/custom_loading_api.dart';
import '../../../controller/app_settings/app_settings_controller.dart';
import '../../../controller/auth/login/signin_controller.dart';
import '../../../controller/auth/registration/kyc_form_controller.dart';
import '../../../controller/fingerprint/fingerprint_controller.dart';
import '../../../language/language_controller.dart';
import '../../../routes/routes.dart';
import '../../../utils/basic_screen_imports.dart';
import '../../../utils/responsive_layout.dart';
import '../../../widgets/buttons/custom_text_button.dart';
import '../../../widgets/dropdown/input_dropdown.dart';
import '../../../widgets/inputs/custom_country_drop_down.dart';
import '../../../widgets/inputs/password_input_widget.dart';
import '../../../widgets/inputs/phone_number_with_contry_code_input.dart';
import '../../../widgets/logo/basic_logo_widget.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final controller = Get.put(SignInController());

  final phoneNumberFormKey = GlobalKey<FormState>();

  final signInFormKey = GlobalKey<FormState>();

  final forgotPasswordFormKey = GlobalKey<FormState>();

  final fingerprintController = Get.put(FingerprintController());
  final languageController = Get.put(LanguageController());
  final basicDataController = Get.put(BasicDataController());
  var isPhoneAuth = Get.find<AppSettingsController>().isPhoneAuth.value;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: Obx(
          () => basicDataController.isLoading
              ? const CustomLoadingAPI()
              : basicDataController.hasError
                  ? _retryWidget(context)
                  : _bodyWidget(context),
        ),
      ),
    );
  }

  // Shown when the basic-data API fails — offers a retry instead of an
  // endless spinner.
  Widget _retryWidget(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize),
        child: Column(
          mainAxisAlignment: mainCenter,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: Dimensions.iconSizeLarge * 2,
              color: CustomColor.primaryLightColor.withValues(alpha: 0.4),
            ),
            verticalSpace(Dimensions.heightSize),
            TitleHeading3Widget(
              text: Strings.somethingWentWrong,
              textAlign: TextAlign.center,
            ),
            verticalSpace(Dimensions.heightSize * 2),
            PrimaryButton(
              title: Strings.tryAgain,
              onPressed: () => basicDataController.getBasicData(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    // Clamped scroll: no overscroll bounce, so the logo never slides under
    // the status bar and the scaffold background never peeks out below the
    // white sheet. Scrolling still engages when the keyboard opens.
    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(overscroll: false),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            _logoWidget(context, logoHeight: height * 0.27),
            _bottomContainerWidget(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _titleAndSubtitleWidget(context),
                  _inputAndForgotWidget(context),
                  _buttonWidget(context),
                  verticalSpace(Dimensions.heightSize * 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Container _logoWidget(BuildContext context, {required double logoHeight}) {
    return Container(
      // height: logoHeight,
      padding: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 0.8,
        bottom: Dimensions.marginSizeVertical * 0.8,
      ),
      child: BasicLogoWidget(),
    );
  }

  Container _bottomContainerWidget(
    BuildContext context, {
    required Widget child,
  }) {
    // Wise-style: an edge-to-edge white sheet that anchors to the bottom of
    // the screen — no floating card, no side gaps.
    Radius borderRadius = const Radius.circular(28);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.only(
          topLeft: borderRadius,
          topRight: borderRadius,
        ),
        boxShadow: [
          BoxShadow(
            color: CustomColor.blackColor.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize,
        vertical: Dimensions.paddingSize * 0.8,
      ),
      child: child,
    );
  }

  Container _titleAndSubtitleWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: Dimensions.marginSizeVertical * 0.5,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          // Wise-style oversized display heading.
          TitleHeading2Widget(
            text: Strings.signInInformation.tr,
            fontSize: Dimensions.headingTextSize1 * 1.2,
            fontWeight: FontWeight.w800,
          ),
          verticalSpace(Dimensions.heightSize * 0.7),
          TitleHeading4Widget(text: Strings.signInInformationSubtitle.tr),
        ],
      ),
    );
  }

  Obx _inputAndForgotWidget(BuildContext context) {
    return Obx(
      () => Form(
        key: signInFormKey,
        child: Column(
          crossAxisAlignment: crossEnd,
          children: [
            isPhoneAuth
                ? Column(
                    crossAxisAlignment: crossStart,
                    children: [
                      const TitleHeading4Widget(
                        text: Strings.loginType,
                        fontWeight: FontWeight.w600,
                      ),
                      verticalSpace(7),
                      InputDropDown(
                        itemsList: controller.logInTypeList,
                        selectMethod: controller.selectedLogInType,
                        onChanged: (v) {
                          controller.selectedLogInType.value = v!;
                          controller.selectedLogInID.value = v == 'Email'
                              ? 0
                              : 1;

                          controller.selectedPhoneCode.value =
                              basicDataController
                                  .basicDataModel
                                  .data
                                  .countries
                                  .first
                                  .mobileCode;
                        },
                      ),
                      verticalSpace(Dimensions.heightSize),
                    ],
                  )
                : _loginWithEmailWidget(),
            _emailInputWidget(),
            _phoneInputWidget(),
            verticalSpace(Dimensions.heightSize * 0.7),
            if (controller.selectedLogInID.value != -1)
              PasswordInputWidget(
                controller: controller.passwordController,
                hint: Strings.password.tr,
                label: Strings.password.tr,
              ),
            verticalSpace(Dimensions.heightSize * 0.3),
            InkWell(
              onTap: () {
                _openDialogue(context);
                controller.selectedPhoneCode.value = basicDataController
                    .basicDataModel
                    .data
                    .countries
                    .first
                    .mobileCode;
              },

              child: TitleHeading4Widget(
                fontWeight: FontWeight.w700,
                fontSize: Dimensions.headingTextSize4,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkColor
                    : CustomColor.primaryLightColor,
                text: Strings.forgotPassword.tr,
              ),
            ),
            // verticalSpace(Dimensions.heightSize),
            // PrimaryInputWidget(
            //   controller: controller.emailController,
            //   hint: Strings.enterEmailAddress.tr,
            //   label: Strings.emailAddress.tr,
            // ),
            // verticalSpace(Dimensions.heightSize * 0.7),
            // PasswordInputWidget(
            //   controller: controller.passwordController,
            //   hint: Strings.password.tr,
            //   label: Strings.password.tr,
            // ),
            // verticalSpace(Dimensions.heightSize * 0.3),
            // InkWell(
            //   onTap: () => _openDialogue(context),
            //   child: TitleHeading4Widget(
            //     fontWeight: FontWeight.w600,
            //     fontSize: Dimensions.headingTextSize5,
            //     color: Get.isDarkMode
            //         ? CustomColor.primaryDarkTextColor
            //         : CustomColor.primaryTextColor,
            //     text: Strings.forgotPassword.tr,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _phoneInputWidget() {
    return controller.selectedLogInID.value == 1
        ? Column(
            crossAxisAlignment: crossStart,
            children: [
              const TitleHeading4Widget(
                text: Strings.selectCountry,
                fontWeight: FontWeight.w600,
              ),
              verticalSpace(Dimensions.heightSize * 0.7),

              CustomCountryDropDown<Country>(
                hintTitle: basicDataController
                    .basicDataModel
                    .data
                    .countries
                    .first
                    .name,
                isShowCountryCode: true,
                flag: basicDataController
                    .basicDataModel
                    .data
                    .countries
                    .first
                    .iso2
                    .toLowerCase(),
                items: basicDataController.basicDataModel.data.countries,
                onChanged: (v) {
                  controller.selectedPhoneCode.value = v!.mobileCode;
                },
              ),
              // ProfileCountryCodePickerWidget(
              //   initialSelection: 'US',
              //   onChanged: (value) {
              //     controller.selectedPhoneCode.value = value.toString();
              //   },
              //   controller: controller.countryController,
              // ),
              PhoneNumberInputWidget(
                readOnly: false,
                countryCode: controller.selectedPhoneCode,
                controller: controller.phoneNumberController,
                hint: Strings.enterPhone,
                label: Strings.phoneNumber,
              ),
            ],
          )
        : Container();
  }

  Widget _loginWithEmailWidget() {
    return Column(
      children: [
        PrimaryInputWidget(
          controller: controller.emailController,
          hint: Strings.enterEmailAddress.tr,
          label: Strings.emailAddress.tr,
        ),
        verticalSpace(Dimensions.heightSize * 0.7),
        PasswordInputWidget(
          controller: controller.passwordController,
          hint: Strings.password.tr,
          label: Strings.password.tr,
        ),
      ],
    );
  }

  Widget _emailInputWidget() {
    return controller.selectedLogInID.value == 0
        ? PrimaryInputWidget(
            controller: controller.emailController,
            hint: Strings.enterEmailAddress.tr,
            label: Strings.emailAddress.tr,
          )
        : Container();
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical,
        bottom: Dimensions.marginSizeVertical,
      ),
      child: Column(
        mainAxisAlignment: mainCenter,
        children: [
          Obx(
            () => controller.isLoading
                ? const CustomLoadingAPI()
                : PrimaryButton(
                    title: Strings.signIn.tr,
                    onPressed: () {
                      if (signInFormKey.currentState!.validate()) {
                        controller.loginProcess();
                      }
                    },
                    buttonTextColor: CustomColor.whiteColor,
                  ),
          ),
          verticalSpace(Dimensions.heightSize),
          Visibility(
            visible:
                fingerprintController.supportState == SupportState.supported &&
                LocalStorages.isLoggedIn(),
            child: PrimaryButton(
              title: Strings.signInWithTouchId.tr,
              onPressed: () async {
                bool isAuthenticated =
                    await Authentication.authenticateWithBiometrics();

                if (isAuthenticated) {
                  Get.offAndToNamed(Routes.bottomNavBarScreen);
                } else {
                  debugPrint('isAuthenticated : false');
                }
              },
              buttonTextColor: CustomColor.whiteColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 1.4),
          Obx(
            () => RichText(
              text: TextSpan(
                text: languageController.getTranslation(Strings.haveAccount),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: Dimensions.headingTextSize5,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
                      : CustomColor.primaryTextColor.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  WidgetSpan(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.widthSize * 0.3,
                      ),
                      child: CustomTextButton(
                        onPressed: () {
                          controller.onPressedSignUP();
                        },
                        text: languageController.getTranslation(
                          Strings.richSignUp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future _openDialogue(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.transparent,
        alignment: Alignment.center,
        insetPadding: EdgeInsets.all(Dimensions.paddingSize * 0.3),
        contentPadding: EdgeInsets.zero,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Builder(
          builder: (context) {
            var width = MediaQuery.of(context).size.width;
            return Stack(
              children: [
                Container(
                  width: width * 0.84,
                  margin: EdgeInsets.all(Dimensions.paddingSize * 0.5),
                  padding: EdgeInsets.all(Dimensions.paddingSize * 0.9),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.primaryBGDarkColor
                        : CustomColor.whiteColor,
                    borderRadius: BorderRadius.circular(
                      Dimensions.radius * 1.4,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: crossStart,
                    children: [
                      SizedBox(height: Dimensions.heightSize * 2),
                      TitleHeading2Widget(text: Strings.forgotPassword.tr),
                      verticalSpace(Dimensions.heightSize * 0.5),
                      TitleHeading4Widget(
                        text: Strings.pleaseEnterYourRegister.tr,
                      ),
                      SizedBox(height: Dimensions.heightSize * 1),
                      isPhoneAuth
                          ? Column(
                              children: [
                                InputDropDown(
                                  itemsList: controller.logInTypeList,
                                  selectMethod: controller.selectedLogInType,
                                  onChanged: (v) {
                                    controller.selectedLogInType.value = v!;
                                    controller.selectedLogInID.value =
                                        v == 'Email' ? 0 : 1;
                                  },
                                ),
                                Obx(
                                  () => Form(
                                    key: forgotPasswordFormKey,
                                    child: Column(
                                      crossAxisAlignment: crossStart,
                                      children: [
                                        verticalSpace(
                                          Dimensions.heightSize * 0.5,
                                        ),
                                        if (controller
                                                .selectedLogInType
                                                .value ==
                                            'Email') ...[
                                          PrimaryInputWidget(
                                            controller: controller
                                                .emailForgotController,
                                            hint: Strings.enterEmailAddress.tr,
                                            label: Strings.emailAddress.tr,
                                          ),
                                        ] else ...[
                                          const TitleHeading4Widget(
                                            text: Strings.selectCountry,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          verticalSpace(
                                            Dimensions.heightSize * 0.7,
                                          ),

                                          // ProfileCountryCodePickerWidget(
                                          //   initialSelection: 'US',
                                          //   onChanged: (value) {
                                          //     controller.selectedPhoneCode.value =
                                          //         value.toString();
                                          //   },
                                          //   controller: controller.countryController,
                                          // ),
                                          CustomCountryDropDown<Country>(
                                            hintTitle: basicDataController
                                                .basicDataModel
                                                .data
                                                .countries
                                                .first
                                                .name,
                                            isShowCountryCode: true,
                                            flag: basicDataController
                                                .basicDataModel
                                                .data
                                                .countries
                                                .first
                                                .iso2
                                                .toLowerCase(),
                                            items: basicDataController
                                                .basicDataModel
                                                .data
                                                .countries,
                                            onChanged: (v) {
                                              controller
                                                      .selectedPhoneCode
                                                      .value =
                                                  v!.mobileCode;
                                            },
                                          ),

                                          PhoneNumberInputWidget(
                                            readOnly: false,
                                            countryCode:
                                                controller.selectedPhoneCode,
                                            controller: controller
                                                .phoneNumberForgotController,
                                            hint: Strings.enterPhone,
                                            label: Strings.phoneNumber,
                                          ),
                                        ],
                                        verticalSpace(
                                          Dimensions.heightSize * 0.5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Form(
                              key: forgotPasswordFormKey,
                              child: PrimaryInputWidget(
                                controller: controller.emailForgotController,
                                hint: Strings.enterEmailAddress.tr,
                                label: Strings.emailAddress.tr,
                              ),
                            ),
                      verticalSpace(Dimensions.heightSize * 0.5),
                      Obx(
                        () => controller.isSendForgotOTPLoading
                            ? const CustomLoadingAPI()
                            : PrimaryButton(
                                title: Strings.forgotPassword.tr,
                                onPressed: () {
                                  if (forgotPasswordFormKey.currentState!
                                      .validate()) {
                                    controller.goToForgotEmailVerification();
                                  }
                                },
                                borderColor: CustomColor.primaryLightColor,
                              ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: CircleAvatar(
                      backgroundColor: CustomColor.primaryLightColor,
                      child: const Icon(
                        Icons.close,
                        color: CustomColor.whiteColor,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ).customGlassWidget(blurY: 1, blurX: 1),
    );
  }
}
