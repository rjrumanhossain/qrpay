import 'package:cached_network_image/cached_network_image.dart';

import '/backend/local_storage/local_storage.dart';
import '/routes/routes.dart';
import '/utils/basic_screen_imports.dart';
import '/utils/responsive_layout.dart';
import '../../controller/app_settings/app_settings_controller.dart';
import '../../controller/splsh_onboard/onboard_controller.dart';

/// Wise-style onboarding: clean light scaffold, contained illustration on a
/// soft-green panel, oversized near-black title, muted subtitle, pill dots
/// and a neon CTA. (Replaces the old full-bleed liquid-swipe with white
/// text overlays.)
class OnboardScreen extends StatelessWidget {
  OnboardScreen({super.key});
  final controller = Get.put(OnBoardController());
  final appSettingsController = Get.find<AppSettingsController>();

  bool get _dark => Get.isDarkMode;

  Color get _headingColor =>
      _dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;

  Color get _secondaryText => _dark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.9,
            ),
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                verticalSpace(Dimensions.heightSize * 0.8),
                _topBarWidget(context),
                Expanded(
                  child: PageView.builder(
                    controller: controller.pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: appSettingsController.onboardScreen.length,
                    onPageChanged: (index) {
                      controller.selectedIndex.value = index;
                    },
                    itemBuilder: (context, index) => _pageWidget(
                      context,
                      appSettingsController.onboardScreen[index],
                    ),
                  ),
                ),
                _dotsWidget(),
                verticalSpace(Dimensions.heightSize * 1.4),
                _ctaWidget(),
                verticalSpace(Dimensions.heightSize * 1.2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // App name + Skip.
  Widget _topBarWidget(BuildContext context) {
    return Row(
      mainAxisAlignment: mainSpaceBet,
      children: [
        CustomTitleHeadingWidget(
          text: Strings.appName,
          style: CustomStyle.darkHeading3TextStyle.copyWith(
            fontWeight: FontWeight.w800,
            color: _dark
                ? CustomColor.brightGreenColor
                : CustomColor.primaryLightColor,
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radius * 3),
          onTap: () {
            Get.toNamed(Routes.signInScreen);
            LocalStorages.saveOnboardDoneOrNot(isOnBoardDone: true);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.widthSize * 0.8,
              vertical: Dimensions.heightSize * 0.3,
            ),
            child: CustomTitleHeadingWidget(
              text: Strings.skip,
              style: CustomStyle.darkHeading4TextStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: _secondaryText,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Illustration panel + title + subtitle for one onboarding page.
  Widget _pageWidget(BuildContext context, dynamic data) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        verticalSpace(Dimensions.heightSize * 1.2),
        // Contained illustration on a soft-green rounded panel.
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: _dark
                  ? CustomColor.whiteColor.withValues(alpha: 0.05)
                  : CustomColor.kDarkBlue,
              borderRadius: BorderRadius.circular(Dimensions.radius * 2.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              imageUrl:
                  "${Get.find<AppSettingsController>().baseUrl.value}${appSettingsController.appSettingsModel.data.screenImagePath}/${data.image}",
              placeholder: (context, url) => Container(),
              errorWidget: (context, url, error) => Icon(
                Icons.qr_code_rounded,
                size: Dimensions.iconSizeLarge * 3,
                color: _dark
                    ? CustomColor.brightGreenColor
                    : CustomColor.primaryLightColor,
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        verticalSpace(Dimensions.heightSize * 1.6),
        CustomTitleHeadingWidget(
          text: data.title,
          textAlign: TextAlign.start,
          maxLines: 2,
          textOverflow: TextOverflow.ellipsis,
          style: CustomStyle.darkHeading1TextStyle.copyWith(
            fontWeight: FontWeight.w800,
            color: _headingColor,
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.6),
        CustomTitleHeadingWidget(
          text: data.subTitle,
          textAlign: TextAlign.start,
          maxLines: 3,
          textOverflow: TextOverflow.ellipsis,
          style: CustomStyle.darkHeading4TextStyle.copyWith(
            fontWeight: FontWeight.w500,
            color: _secondaryText,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  // Wise pill dots: stretched forest pill for the active page.
  Widget _dotsWidget() {
    return Obx(() {
      final int active = controller.selectedIndex.value;
      return Row(
        children: List.generate(
          appSettingsController.onboardScreen.length,
          (index) {
            final bool selected = index == active;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: EdgeInsets.only(right: Dimensions.widthSize * 0.5),
              height: Dimensions.heightSize * 0.55,
              width: selected
                  ? Dimensions.widthSize * 2.4
                  : Dimensions.heightSize * 0.55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radius * 3),
                color: selected
                    ? (_dark
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor)
                    : (_dark
                        ? CustomColor.whiteColor.withValues(alpha: 0.2)
                        : CustomColor.borderLightColor),
              ),
            );
          },
        ),
      );
    });
  }

  // Neon CTA: Next -> Get Started on the last page.
  Widget _ctaWidget() {
    return Obx(() {
      final bool last = controller.isLastPage;
      return PrimaryButton(
        title: last ? Strings.getStarted : Strings.next,
        onPressed: () {
          if (last) {
            controller.pageNavigate();
          } else {
            controller.nextPage();
          }
        },
      );
    });
  }
}
