import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:qrpay/backend/local_storage/local_storage.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';

import '../../controller/drawer/setting_controller.dart';
import '../../language/strings.dart';
import '../../language/language_drop_down.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../utils/responsive_layout.dart';
import '../../utils/size.dart';
import '../../utils/theme.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/text_labels/title_heading2_widget.dart';
import '../../widgets/text_labels/title_heading4_widget.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});

  final controller = Get.put(SettingController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.settings),
        body: _bodyWidget(context),
      ),
    );
  }

  Padding _bodyWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.9,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          _settingsCard([
            _settingRow(
              icon: Iconsax.lock_1,
              label: Strings.changePassword,
              onTap: () {
                Get.toNamed(Routes.changePasswordScreen);
              },
              trailing: _chevron(),
            ),
            _rowDivider(),
            _settingRow(
              icon: Iconsax.language_square,
              label: Strings.changeLanguage,
              trailing: ChangeLanguageWidget(),
            ),
            _rowDivider(),
            _settingRow(
              icon: Iconsax.moon,
              label: Strings.changeThemes,
              onTap: () {
                Themes().switchTheme();
                Get.back();
              },
              trailing: SizedBox(
                height: Dimensions.heightSize * 1.8,
                child: Switch.adaptive(
                  value: Themes().theme == ThemeMode.dark,
                  activeColor: CustomColor.brightGreenColor,
                  activeTrackColor: CustomColor.primaryLightColor,
                  onChanged: (value) {
                    Themes().switchTheme();
                  },
                ),
              ),
            ),
          ]),
          _settingsCard([
            Obx(
              () => controller.isLoading
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Dimensions.paddingSize * 0.5,
                      ),
                      child: const CustomLoadingAPI(),
                    )
                  : _settingRow(
                      icon: Iconsax.trash,
                      label: Strings.deleteAccount,
                      destructive: true,
                      onTap: () {
                        _openDialogueForDeleteAccount(context);
                      },
                      trailing: _chevron(destructive: true),
                    ),
            ),
          ]),
        ],
      ),
    );
  }

  // Wise-style settings card wrapping grouped rows.
  Container _settingsCard(List<Widget> children) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.6,
      ),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.3),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.06)
              : CustomColor.borderLightColor,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _rowDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Get.isDarkMode
          ? CustomColor.whiteColor.withValues(alpha: 0.06)
          : CustomColor.borderLightColor.withValues(alpha: 0.7),
    );
  }

  Widget _chevron({bool destructive = false}) {
    return Icon(
      Iconsax.arrow_right_3,
      size: Dimensions.iconSizeDefault * 1.1,
      color: destructive
          ? CustomColor.redColor
          : (Get.isDarkMode
              ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.5)
              : CustomColor.primaryLightColor.withValues(alpha: 0.5)),
    );
  }

  // Wise-style settings row: soft-green icon chip + label + trailing control.
  Widget _settingRow({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    Widget? trailing,
    bool destructive = false,
  }) {
    final Color chipBg = destructive
        ? CustomColor.redColor.withValues(alpha: 0.12)
        : (Get.isDarkMode
            ? CustomColor.whiteColor.withValues(alpha: 0.08)
            : CustomColor.kDarkBlue);
    final Color iconColor = destructive
        ? CustomColor.redColor
        : (Get.isDarkMode
            ? CustomColor.brightGreenColor
            : CustomColor.primaryLightColor);
    final Color labelColor = destructive
        ? CustomColor.redColor
        : (Get.isDarkMode
            ? CustomColor.primaryDarkTextColor
            : CustomColor.primaryTextColor);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radius),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.paddingSize * 0.5,
        ),
        child: Row(
          children: [
            Container(
              alignment: Alignment.center,
              height: Dimensions.heightSize * 2.8,
              width: Dimensions.heightSize * 2.8,
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(Dimensions.radius),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: Dimensions.iconSizeLarge,
              ),
            ),
            horizontalSpace(Dimensions.widthSize * 1.4),
            Expanded(
              child: TitleHeading4Widget(
                text: label,
                fontWeight: FontWeight.w600,
                fontSize: Dimensions.headingTextSize3,
                color: labelColor,
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  void _openDialogueForDeleteAccount(
    BuildContext context,
  ) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.transparent,
            alignment: Alignment.center,
            insetPadding: EdgeInsets.all(Dimensions.paddingSize * 0.3),
            contentPadding: EdgeInsets.zero,
            clipBehavior: Clip.antiAliasWithSaveLayer,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Builder(
              builder: (context) {
                var width = MediaQuery.of(context).size.width;
                return Container(
                  width: width * 0.84,
                  margin: EdgeInsets.all(Dimensions.paddingSize * 0.5),
                  padding: EdgeInsets.all(Dimensions.paddingSize * 0.9),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.primaryBGDarkColor
                        : CustomColor.whiteColor,
                    borderRadius:
                        BorderRadius.circular(Dimensions.radius * 2.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: crossCenter,
                    children: [
                      SizedBox(height: Dimensions.heightSize * 2),
                      TitleHeading2Widget(
                        text: Strings.deleteAccount.tr,
                        fontWeight: FontWeight.w800,
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor
                            : CustomColor.primaryTextColor,
                      ),
                      verticalSpace(Dimensions.heightSize * 1),
                      TitleHeading4Widget(
                        text: Strings.deleteAccountSubTitle.tr,
                        textAlign: TextAlign.center,
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor
                                .withValues(alpha: 0.7)
                            : CustomColor.primaryLightTextColor
                                .withValues(alpha: 0.6),
                      ),
                      verticalSpace(Dimensions.heightSize * 1.6),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * .25,
                              child: PrimaryButton(
                                title: Strings.cancel.tr,
                                onPressed: () {
                                  Get.back();
                                },
                                borderColor: CustomColor.primaryLightColor,
                                borderWidth: 1.4,
                                buttonColor: Get.isDarkMode
                                    ? CustomColor.primaryBGDarkColor
                                    : CustomColor.whiteColor,
                                buttonTextColor: CustomColor.primaryLightColor,
                              ),
                            ),
                          ),
                          horizontalSpace(Dimensions.widthSize),
                          Expanded(
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * .25,
                              child: PrimaryButton(
                                title: Strings.okay.tr,
                                onPressed: () {
                                  controller.deleteAccountProcess();
                                  Get.back();
                                  LocalStorages.logout();
                                  Get.offNamedUntil(
                                      Routes.signInScreen, (route) => false);
                                },
                                borderColor: CustomColor.primaryLightColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        });
  }
}
