import 'package:flutter_svg/svg.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../custom_assets/assets.gen.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/basic_screen_imports.dart';

/// Wise-style success screen for a freshly created payment link: hero glyph,
/// success title, a bordered card with the share link + a copy affordance,
/// and copy / share pill actions. Navigation & copy handlers are unchanged.
class ShareLinkScreenMobile extends StatelessWidget {
  const ShareLinkScreenMobile({
    super.key,
    required this.title,
    required this.onTap,
    required this.controller,
    this.isCenterText = true,
    required this.btnName,
    required this.onButtonTap,
  });

  final String title, btnName;
  final VoidCallback onTap;
  final VoidCallback onButtonTap;
  final bool isCenterText;
  final TextEditingController controller;

  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _headingColor =>
      Get.isDarkMode ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          Get.offAllNamed(Routes.bottomNavBarScreen);
        }
      },
      child: Scaffold(
        backgroundColor: Get.isDarkMode
            ? CustomColor.primaryDarkScaffoldBackgroundColor
            : CustomColor.whiteColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Dimensions.marginSizeHorizontal),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: crossCenter,
              children: [
                SvgPicture.asset(Assets.clipart.confirmation),
                verticalSpace(Dimensions.heightSize * 2),
                TitleHeading2Widget(
                  text: title,
                  fontWeight: FontWeight.w800,
                  textAlign: TextAlign.center,
                  color: _headingColor,
                ),
                verticalSpace(Dimensions.heightSize * 1.6),
                _linkCard(context),
                verticalSpace(Dimensions.heightSize * 1.6),
                _actionButtons(context),
                verticalSpace(Dimensions.heightSize * 1.4),
                _createAnotherButton(context),
                _backButtonWidget(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _linkCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.7),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.whiteColor.withValues(alpha: 0.04)
            : CustomColor.primaryLightScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.1)
              : CustomColor.borderLightColor,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                TitleHeading5Widget(
                  text: Strings.copyLink,
                  color: _mutedColor,
                ),
                verticalSpace(Dimensions.heightSize * 0.3),
                Text(
                  controller.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (Get.isDarkMode
                          ? CustomStyle.darkHeading5TextStyle
                          : CustomStyle.lightHeading5TextStyle)
                      .copyWith(
                    fontWeight: FontWeight.w600,
                    color: _headingColor,
                  ),
                ),
              ],
            ),
          ),
          horizontalSpace(Dimensions.widthSize),
          GestureDetector(
            onTap: onTap,
            child: CircleAvatar(
              radius: Dimensions.radius * 2,
              backgroundColor: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.08)
                  : CustomColor.kDarkBlue,
              child: Icon(
                Icons.copy_rounded,
                size: Dimensions.heightSize * 1.6,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor
                    : CustomColor.primaryLightColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            title: Strings.copy,
            buttonColor: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.primaryLightColor,
            onPressed: onTap,
          ),
        ),
        horizontalSpace(Dimensions.widthSize),
        Expanded(
          child: PrimaryButton(
            title: Strings.share,
            onPressed: () {
              Share.share(controller.text);
            },
          ),
        ),
      ],
    );
  }

  Widget _createAnotherButton(BuildContext context) {
    return PrimaryButton(
      title: btnName,
      buttonColor: CustomColor.transparent,
      borderColor: CustomColor.primaryLightColor,
      borderWidth: 1.4,
      buttonTextColor: Get.isDarkMode
          ? CustomColor.brightGreenColor
          : CustomColor.primaryLightColor,
      onPressed: onButtonTap,
    );
  }

  Widget _backButtonWidget(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.offAllNamed(Routes.bottomNavBarScreen);
      },
      child: Padding(
        padding: EdgeInsets.only(top: Dimensions.paddingVerticalSize),
        child: TitleHeading4Widget(
          text: Strings.backtoHome,
          fontWeight: FontWeight.w600,
          color: Get.isDarkMode
              ? CustomColor.brightGreenColor
              : CustomColor.primaryLightColor,
        ),
      ),
    );
  }
}
