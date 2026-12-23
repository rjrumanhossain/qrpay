import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qrpay/backend/model/auth/registation/basic_data_model.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/controller/app_settings/app_settings_controller.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/buttons/custom_text_button.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';
import 'package:qrpay/widgets/text_labels/title_heading2_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';

import '../../../controller/auth/registration/kyc_form_controller.dart';
import '../../../controller/auth/registration/registration_controller.dart';
import '../../../language/strings.dart';
import '../../../language/language_controller.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/dropdown/input_dropdown.dart';
import '../../../widgets/inputs/custom_country_drop_down.dart';
import '../../../widgets/inputs/phone_number_with_contry_code_input.dart';
import '../../../widgets/inputs/primary_input_filed.dart';
import '../../../widgets/logo/basic_logo_widget.dart';

final phoneNumberFormKey = GlobalKey<FormState>();

class RegistrationScreen extends StatelessWidget {
  RegistrationScreen({super.key});

  final basicDataController = Get.put(BasicDataController());

  final _signUpFormKey = GlobalKey<FormState>();
  final controller = Get.put(RegistrationController());
  final languageController = Get.put(LanguageController());

  final isPhoneAuth = Get.find<AppSettingsController>().isPhoneAuth.value;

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
              : _bodyWidget(context),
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
          // Wise-style oversized display heading (matches signin_screen).
          TitleHeading2Widget(
            text: Strings.signUpInformation.tr,
            fontSize: Dimensions.headingTextSize1 * 1.2,
            fontWeight: FontWeight.w800,
          ),
          verticalSpace(Dimensions.heightSize * 0.7),
          TitleHeading4Widget(text: Strings.signUpDetails.tr),
        ],
      ),
    );
  }

  Obx _inputAndForgotWidget(BuildContext context) {
    return Obx(
      () => Container(
        margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 0.8),
        child: Form(
          key: _signUpFormKey,
          child: Column(
            crossAxisAlignment: crossStart,
            mainAxisSize: mainMin,
            children: [
              isPhoneAuth
                  ? Column(
                      crossAxisAlignment: crossStart,
                      children: [
                        const TitleHeading4Widget(
                          text: Strings.registerType,
                          fontWeight: FontWeight.w600,
                        ),
                        verticalSpace(Dimensions.heightSize * 0.7),
                        InputDropDown(
                          itemsList: controller.logInTypeList,
                          selectMethod: controller.selectedLogInType,
                          onChanged: (v) {
                            controller.selectedLogInType.value = v!;
                            controller.selectedRegID.value = v == 'Email'
                                ? 0
                                : 1;
                          },
                        ),
                      ],
                    )
                  : _registerWithOnlyEmail(),

              verticalSpace(Dimensions.heightSize * 0.7),
              _emailInputWidget(),
              _phoneInputWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        bottom: Dimensions.marginSizeVertical,
        top: Dimensions.marginSizeVertical,
      ),
      child: Column(
        mainAxisAlignment: mainCenter,
        children: [
          Obx(
            () => controller.isLoading
                ? const CustomLoadingAPI()
                : PrimaryButton(
                    title: Strings.signUp.tr,
                    onPressed: () {
                      if (_signUpFormKey.currentState!.validate()) {
                        controller.checkExistUserProcess();
                      }
                    },
                    buttonTextColor: CustomColor.whiteColor,
                  ),
          ),
          verticalSpace(Dimensions.heightSize * 2.5),
          RichText(
            text: TextSpan(
              text: languageController.getTranslation(
                Strings.alreadyHaveAnAccount,
              ),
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
                        controller.onPressedSignIn();
                      },
                      text: languageController.getTranslation(
                        Strings.richSignIn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emailInputWidget() {
    return controller.selectedRegID.value == 0
        ? PrimaryInputWidget(
            controller: controller.emailController,
            hint: Strings.enterEmailAddress.tr,
            label: Strings.emailAddress.tr,
          )
        : Container();
  }

  Widget _registerWithOnlyEmail() {
    return PrimaryInputWidget(
      controller: controller.emailController,
      hint: Strings.enterEmailAddress.tr,
      label: Strings.emailAddress.tr,
    );
  }

  Widget _phoneInputWidget() {
    return controller.selectedRegID.value == 1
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
              //     controller.selectedPhoneCode.value = value.dialCode!;
              //     controller.countryCode.value = value.dialCode!;
              //     controller.countryName.value = value.name!;
              //   },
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
}
