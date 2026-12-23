import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/views/others/custom_image_widget.dart';

import '../../custom_assets/assets.gen.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';

// ignore_for_file: deprecated_member_use
BottomAppBar buildBottomNavigationMenu(context, bottomNavBarController) {
  return BottomAppBar(
    elevation: 0,
    color: CustomColor.transparent,
    child: Container(
      height: Dimensions.heightSize * 5,
      // Wise-style: white bar, forest-green active items, bright-green scan CTA.
      decoration: BoxDecoration(
        color: CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 3.22),
        border: Border.all(color: CustomColor.borderLightColor),
        boxShadow: [
          BoxShadow(
            color: CustomColor.blackColor.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          bottomItemWidget(Assets.icon.home, bottomNavBarController, 0),
          // Prominent center scan action — this is a QR-first payments app.
          GestureDetector(
            onTap: () {
              Get.toNamed(Routes.qRCodeScreen);
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: CustomColor.brandGradient,
              ),
              alignment: Alignment.center,
              child: CustomImageWidget(
                path: Assets.icon.scan,
                color: CustomColor.whiteColor,
                width: Dimensions.heightSize * 2.2,
                height: Dimensions.heightSize * 2.2,
              ),
            ),
          ),
          bottomItemWidget(Assets.icon.kycUpdate, bottomNavBarController, 1),
        ],
      ),
    ),
  );
}

Expanded bottomItemWidget(var icon, bottomNavBarController, page) {
  return Expanded(
    child: GestureDetector(
      onTap: () {
        bottomNavBarController.selectedIndex.value = page;
      },
      child: SvgPicture.asset(
        icon,
        color: bottomNavBarController.selectedIndex.value == page
            ? CustomColor.primaryLightColor
            : CustomColor.primaryLightTextColor.withValues(alpha: 0.35),
        height: Dimensions.iconSizeLarge,
      ),
    ),
  );
}
