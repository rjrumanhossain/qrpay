import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/controller/navbar/navbar_controller.dart';
import 'package:qrpay/custom_assets/assets.gen.dart';
import 'package:qrpay/routes/routes.dart';
import 'package:qrpay/views/others/custom_image_widget.dart';

import '../../backend/utils/app_upgrader.dart';
import '../../language/strings.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../widgets/bottom_navbar/bottom_navber.dart';
import '../../widgets/drawer/drawer_widget.dart';
import '../../widgets/text_labels/title_heading4_widget.dart';

class BottomNavBarScreen extends StatelessWidget {
  final bottomNavBarController = Get.put(NavbarController(), permanent: false);
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  BottomNavBarScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Force-update gate: shows a blocking dialog whenever a newer store
    // version is available. Placed on the main hub so every logged-in user
    // passes through it.
    return AppUpgrader.wrap(
      child: Obx(
        () => Scaffold(
          drawer: CustomDrawer(),
          key: scaffoldKey,
          appBar: appBarWidget(context),
          extendBody: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          bottomNavigationBar:
              buildBottomNavigationMenu(context, bottomNavBarController),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          body: bottomNavBarController
              .page[bottomNavBarController.selectedIndex.value],
        ),
      ),
    );
  }

  AppBar appBarWidget(BuildContext context) {
    bool isTablet() {
      return MediaQuery.of(context).size.shortestSide >= 600;
    }

    // Wise-style: light top bar with forest-green icons on the home tab.
    final Color appBarIconColor =
        Get.isDarkMode ? CustomColor.whiteColor : CustomColor.primaryLightColor;
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      centerTitle: true,
      leading: bottomNavBarController.selectedIndex.value == 0
          ? GestureDetector(
              onTap: () {
                scaffoldKey.currentState!.openDrawer();
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: isTablet()
                      ? Dimensions.marginSizeHorizontal * 0.2
                      : Dimensions.marginSizeHorizontal,
                  right: isTablet() ? 0 : Dimensions.marginSizeHorizontal * 0.2,
                ),
                child: CustomImageWidget(
                  path: Assets.icon.drawerMenu,
                  height: Dimensions.heightSize * 2,
                  width: Dimensions.widthSize * 2.8,
                  color: appBarIconColor,
                ),
              ),
            )
          : Container(),
      title: bottomNavBarController.selectedIndex.value == 0
          ? Padding(
              padding: EdgeInsets.all(Dimensions.paddingSize * 1.2),
              child: TitleHeading4Widget(
                  text: Strings.appName,
                  fontWeight: FontWeight.w700,
                  color: appBarIconColor,
                  fontSize: Dimensions.headingTextSize1 * 0.8),
            )
          : Container(
              padding: EdgeInsets.only(left: Dimensions.marginSizeHorizontal),
              child: TitleHeading4Widget(
                text: Strings.notification,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w500,
                fontSize: Dimensions.headingTextSize1 * 0.8,
                color: Get.isDarkMode
                    ? CustomColor.whiteColor
                    : CustomColor.primaryLightColor,
              ),
            ),
      actions: [
        bottomNavBarController.selectedIndex.value == 0
            ? Padding(
                padding: EdgeInsets.only(
                    right: Dimensions.marginSizeHorizontal * 0.6),
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed(Routes.profileScreen);
                  },
                  child: CustomImageWidget(
                    path: Assets.icon.profile,
                    height: Dimensions.heightSize * 2,
                    width: Dimensions.widthSize * 2.8,
                    color: appBarIconColor,
                  ),
                ),
              )
            : Container(),
      ],
    );
  }
}
