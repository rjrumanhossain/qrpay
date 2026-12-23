import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/controller/profile/update_profile_controller.dart';
import 'package:qrpay/utils/custom_style.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/views/others/custom_image_widget.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/shimmer/app_shimmer.dart';

import '../../controller/app_settings/app_settings_controller.dart';
import '../../controller/navbar/dashboard_controller.dart';
import '../../custom_assets/assets.gen.dart';
import '../../language/strings.dart';
import '../../routes/routes.dart';
import '../../utils/custom_color.dart';
import '../../widgets/text_labels/custom_title_heading_widget.dart';
import '../../widgets/text_labels/title_heading4_widget.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final controller = Get.put(UpdateProfileController());

  // ---- Wise-style palette helpers -----------------------------------------
  bool get _dark => Get.isDarkMode;

  Color get _cardColor =>
      _dark ? CustomColor.whiteColor.withValues(alpha: 0.05) : CustomColor.whiteColor;

  Color get _borderColor => _dark
      ? CustomColor.whiteColor.withValues(alpha: 0.1)
      : CustomColor.borderLightColor;

  Color get _headingColor =>
      _dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;

  Color get _secondaryText => _dark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: AppBarWidget(text: Strings.profile.tr),
        body: Obx(
          () => controller.isLoading
              ? const ShimmerLoadingList()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.8,
        vertical: Dimensions.marginSizeVertical * 0.6,
      ),
      children: [
        _userImageText(context),
        _menuCard(context),
      ],
    );
  }

  // Circular avatar + bold name + muted email (Wise identity block).
  Column _userImageText(BuildContext context) {
    var data = controller.profileModel.data;

    final image =
        '${Get.find<AppSettingsController>().baseUrl.value}${data.imagePath}/${data.user.image}';
    final defaultImage =
        '${Get.find<AppSettingsController>().baseUrl.value}${data.imagePath}/${data.defaultImage}';
    final double avatarSize = Dimensions.heightSize * 7;
    return Column(
      mainAxisAlignment: mainCenter,
      children: [
        Center(
          child: Container(
            margin: EdgeInsets.only(
              top: Dimensions.marginSizeVertical * 0.5,
              bottom: Dimensions.marginSizeVertical * 0.8,
            ),
            height: avatarSize,
            width: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CustomColor.kDarkBlue,
              border: Border.all(color: _borderColor),
            ),
            child: ClipOval(
              child: FadeInImage(
                height: double.infinity,
                width: double.infinity,
                fit: BoxFit.cover,
                image: CachedNetworkImageProvider(
                  data.imagePath.isNotEmpty ? image : defaultImage,
                ),
                placeholder: AssetImage(Assets.clipart.user.path),
                imageErrorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    Assets.clipart.user.path,
                    height: double.infinity,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
          ),
        ),
        CustomTitleHeadingWidget(
          text: data.user.username,
          style: (_dark
                  ? CustomStyle.darkHeading2TextStyle
                  : CustomStyle.lightHeading2TextStyle)
              .copyWith(
            fontWeight: FontWeight.w800,
            color: _headingColor,
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.2),
        TitleHeading4Widget(
          text: data.user.email,
          fontWeight: FontWeight.w500,
          color: _secondaryText,
        ),
        verticalSpace(Dimensions.heightSize * 1.6),
      ],
    );
  }

  // One white card holding all account actions as Wise rows.
  Widget _menuCard(BuildContext context) {
    final bool showPin = Get.find<DashBoardController>().pinVerification.value;
    final List<Widget> rows = [
      _menuRow(
        icon: Assets.icon.profile,
        title: Strings.updateProfile,
        onTap: () => Get.toNamed(Routes.updateProfileScreen),
      ),
      _menuRow(
        icon: Assets.icon.kycUpdate,
        title: Strings.updateKYC,
        onTap: () => Get.toNamed(Routes.updateKycScreen),
      ),
      _menuRow(
        icon: Assets.icon.twoFa,
        title: Strings.fA2Security,
        onTap: () => Get.toNamed(Routes.enable2FaScreen),
      ),
      if (showPin)
        _menuRow(
          icon: Assets.icon.twoFa,
          title: Strings.pinSetup,
          onTap: () => Get.toNamed(Routes.pinSetupScreen),
        ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.8),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: Dimensions.widthSize * 5.4,
                endIndent: Dimensions.widthSize * 1.2,
                color: _borderColor.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }

  // Soft-green icon chip + bold title + chevron (drawer/settings pattern).
  Widget _menuRow({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(Dimensions.radius * 1.8),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.6,
          vertical: Dimensions.paddingSize * 0.55,
        ),
        child: Row(
          children: [
            Container(
              alignment: Alignment.center,
              height: Dimensions.heightSize * 2.2,
              width: Dimensions.heightSize * 2.2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radius),
                color: _dark
                    ? CustomColor.whiteColor.withValues(alpha: 0.08)
                    : CustomColor.kDarkBlue,
              ),
              child: CustomImageWidget(
                path: icon,
                height: Dimensions.heightSize * 1.3,
                width: Dimensions.heightSize * 1.3,
                color: _dark
                    ? CustomColor.brightGreenColor
                    : CustomColor.primaryLightColor,
              ),
            ),
            horizontalSpace(Dimensions.widthSize * 1.2),
            Expanded(
              child: TitleHeading4Widget(
                text: title,
                fontWeight: FontWeight.w700,
                color: _headingColor,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: _secondaryText,
              size: Dimensions.iconSizeLarge,
            ),
          ],
        ),
      ),
    );
  }
}
