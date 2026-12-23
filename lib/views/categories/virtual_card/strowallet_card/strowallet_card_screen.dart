import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../backend/utils/custom_snackbar.dart';
import '../../../../controller/categories/virtual_card/strowallet_card/strowallelt_info_controller.dart';
import '../../../../language/language_controller.dart';
import '../../../../widgets/text_labels/title_heading5_widget.dart';
import '../../../../custom_assets/assets.gen.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/bottom_navbar/categorie_widget.dart';
import '../../../../widgets/shimmer/app_shimmer.dart';
import 'strowallet_slider.dart';
import 'strowallet_withdraw_screen.dart';

class StrowalletCardScreen extends StatelessWidget {
  const StrowalletCardScreen({super.key, required this.controller});
  final VirtualStrowalletCardController controller;
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.isLoading
          ? const ShimmerLoadingList()
          // The backend rejects every strowallet call until the wallet PIN
          // exists — route the user to PIN setup instead of a dead end.
          : _pinRequired
          ? _pinSetupFallback(context)
          // `strowallet_customer_info` says whether a card holder exists —
          // without one, everything card-related starts at the
          // create-card-holder state (also the fallback when the card API
          // itself failed, since it offers pull-to-refresh).
          : controller.hasCardData.value && controller.holderExists.value
          ? _bodyWidget(context)
          : _createHolderFallback(context),
    );
  }

  /// PIN verification is on but this user never set a PIN — the card API
  /// 400s with "complete your PIN setup", so `hasCardData` stays false.
  bool get _pinRequired =>
      !controller.hasCardData.value &&
      controller.dashboardController.pinVerification.value &&
      !controller.dashboardController.pinStatus.value;

  // PIN-missing state: same card language as the other fallbacks, but the
  // CTA opens the PIN setup screen and refetches on return.
  Widget _pinSetupFallback(BuildContext context) {
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.marginSizeVertical * 0.6,
        ),
        children: [
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: Dimensions.marginSizeHorizontal * 0.8,
            ),
            padding: EdgeInsets.all(Dimensions.paddingSize),
            decoration: BoxDecoration(
              color: Get.isDarkMode
                  ? CustomColor.primaryBGDarkColor
                  : CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
              border: Border.all(
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.08)
                    : CustomColor.borderLightColor,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: Dimensions.iconSizeLarge * 2.6,
                  height: Dimensions.iconSizeLarge * 2.6,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.06)
                        : CustomColor.kDarkBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeLarge * 1.2,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 0.9),
                CustomTitleHeadingWidget(
                  text: Strings.setUpYourPin,
                  textAlign: TextAlign.center,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading3TextStyle
                              : CustomStyle.lightHeading3TextStyle)
                          .copyWith(fontWeight: FontWeight.w700),
                ),
                verticalSpace(Dimensions.heightSize * 0.5),
                CustomTitleHeadingWidget(
                  text: Strings.pinRequiredForVirtualCardHint,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading5TextStyle
                              : CustomStyle.lightHeading5TextStyle)
                          .copyWith(
                            color: Get.isDarkMode
                                ? CustomColor.primaryDarkTextColor.withValues(
                                    alpha: 0.6,
                                  )
                                : CustomColor.primaryLightTextColor.withValues(
                                    alpha: 0.55,
                                  ),
                          ),
                ),
                verticalSpace(Dimensions.heightSize * 1.2),
                PrimaryButton(
                  title: Strings.pinSetup,
                  onPressed: () async {
                    await Get.toNamed(Routes.pinSetupScreen);
                    // Back from PIN setup — retry now that the PIN may exist.
                    controller.getStrowalletCardData();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // No-card-holder state: soft-green chip + explainer + CTA that opens the
  // create flow (which starts with the customer/card-holder form).
  // Pull-to-refresh re-fetches everything (card list + create info).
  Widget _createHolderFallback(BuildContext context) {
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.marginSizeVertical * 0.6,
        ),
        children: [
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: Dimensions.marginSizeHorizontal * 0.8,
            ),
            padding: EdgeInsets.all(Dimensions.paddingSize),
            decoration: BoxDecoration(
              color: Get.isDarkMode
                  ? CustomColor.primaryBGDarkColor
                  : CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
              border: Border.all(
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.08)
                    : CustomColor.borderLightColor,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: Dimensions.iconSizeLarge * 2.6,
                  height: Dimensions.iconSizeLarge * 2.6,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.06)
                        : CustomColor.kDarkBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.credit_card_outlined,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeLarge * 1.2,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 0.9),
                CustomTitleHeadingWidget(
                  text: Strings.createCardCustomer,
                  textAlign: TextAlign.center,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading3TextStyle
                              : CustomStyle.lightHeading3TextStyle)
                          .copyWith(fontWeight: FontWeight.w700),
                ),
                verticalSpace(Dimensions.heightSize * 0.5),
                CustomTitleHeadingWidget(
                  text: Strings.cardHolderRequiredHint,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading5TextStyle
                              : CustomStyle.lightHeading5TextStyle)
                          .copyWith(
                            color: Get.isDarkMode
                                ? CustomColor.primaryDarkTextColor.withValues(
                                    alpha: 0.6,
                                  )
                                : CustomColor.primaryLightTextColor.withValues(
                                    alpha: 0.55,
                                  ),
                          ),
                ),
                verticalSpace(Dimensions.heightSize * 1.2),
                PrimaryButton(
                  title: Strings.createCardCustomer.tr,
                  onPressed: () {
                    Get.toNamed(Routes.crateStrowalletScreen);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Single scrollable page — card block, action rail, then the transaction
  // history inline. (The old DraggableScrollableSheet floated over the
  // action rail at its initial size and left a dead white band around the
  // grab handle — one scroll surface reads far cleaner.)
  Widget _stroWalletCardWidget(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.marginSizeVertical * 0.6,
        ),
        children: [
            Container(
              width: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
                color: Get.isDarkMode
                    ? CustomColor.primaryBGDarkColor
                    : CustomColor.whiteColor,
                border: Border.all(
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.08)
                      : CustomColor.borderLightColor,
                ),
              ),
              margin: EdgeInsets.symmetric(
                horizontal: Dimensions.marginSizeHorizontal * 0.8,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSize * 0.4,
                vertical: Dimensions.paddingSize * 0.4,
              ),
              child: Column(
                mainAxisAlignment: mainCenter,
                mainAxisSize: mainMin,
                children: [
                  StrowalletSlider(),
                  verticalSpace(Dimensions.heightSize * 0.5),
                  Visibility(
                    visible:
                        controller.strowalletCardModel.data.myCards.isNotEmpty,
                    // Horizontally scrollable action rail — fixed-width items
                    // keep every label on one line (a 6-column grid squeezed
                    // "Transaction" into a mid-word wrap).
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        vertical: Dimensions.heightSize * 0.6,
                      ),
                      child: Row(
                        children: [
                          _cardAction(
                            icon: Assets.icon.details,
                            text: Strings.details,
                            onTap: () {
                              controller.getStrowalletCardData();
                              if (controller
                                  .strowalletCardModel
                                  .data
                                  .myCards
                                  .isNotEmpty) {
                                Get.toNamed(
                                  Routes.strowalletCardDetailsScreen,
                                );
                              } else {
                                CustomSnackBar.error(Strings.youDonNotBuyCard);
                              }
                            },
                          ),
                          _cardAction(
                            icon: Assets.icon.fund,
                            text: Strings.fund,
                            onTap: () {
                              controller.getStrowalletCardData();
                              if (controller
                                  .strowalletCardModel
                                  .data
                                  .myCards
                                  .isNotEmpty) {
                                Get.toNamed(Routes.strowalletAddFundScreen);
                              } else {
                                CustomSnackBar.error(Strings.youDonNotBuyCard);
                              }
                            },
                          ),
                          _cardAction(
                            icon: Assets.icon.withdrawCard,
                            text: Strings.withdraw,
                            onTap: () {
                              controller.getStrowalletCardData();
                              if (controller
                                  .strowalletCardModel
                                  .data
                                  .myCards
                                  .isNotEmpty) {
                                Get.to(() => const StrowalletWithdrawScreen());
                              } else {
                                CustomSnackBar.error(Strings.youDonNotBuyCard);
                              }
                            },
                          ),
                          Obx(
                            () => controller.isMakeDefaultLoading
                                ? const CustomLoadingAPI()
                                : _cardAction(
                                    icon: Assets.icon.torch,
                                    text:
                                        controller
                                            .strowalletCardModel
                                            .data
                                            .myCards[controller
                                                .dashboardController
                                                .current
                                                .value]
                                            .isDefault
                                        ? Strings.removeDefault
                                        : Strings.makeDefault,
                                    onTap: () {
                                      controller.makeCardDefaultProcess(
                                        controller
                                            .strowalletCardModel
                                            .data
                                            .myCards[controller
                                                .dashboardController
                                                .current
                                                .value]
                                            .cardId,
                                      );
                                    },
                                  ),
                          ),
                          _cardAction(
                            icon: Assets.icon.transaction,
                            text: Strings.transaction,
                            onTap: () {
                              controller.getStrowalletCardData();
                              if (controller
                                  .strowalletCardModel
                                  .data
                                  .myCards
                                  .isNotEmpty) {
                                Get.toNamed(
                                  Routes.strowalletTransactionHistoryScreen,
                                );
                              } else {
                                CustomSnackBar.error(Strings.youDonNotBuyCard);
                              }
                            },
                          ),
                          if (controller
                              .strowalletCardModel
                              .data
                              .cardCreateAction) ...[
                            _cardAction(
                              icon: Assets.icon.buyGift,
                              text: Strings.createCard,
                              onTap: () {
                                Get.toNamed(Routes.crateStrowalletScreen);
                              },
                            ),
                          ],
                        ],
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

  // Fixed-width action item for the horizontal rail — wide enough that
  // every label ("Transaction", "Make Default") stays on one line.
  Widget _cardAction({
    required String icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: Dimensions.widthSize * 8.2,
      child: CategoriesWidget(icon: icon, text: text, onTap: onTap),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    // No card yet: skip the mock card entirely — a single clear empty
    // state with one call-to-action reads far more professionally.
    if (controller.strowalletCardModel.data.myCards.isEmpty) {
      return _noCardEmptyState(context);
    }
    return _stroWalletCardWidget(context);
  }

  // Empty state shown before the first card purchase — mirrors the app's
  // fallback-state language (icon chip + title + hint + CTA).
  Widget _noCardEmptyState(BuildContext context) {
    final int cardLimit =
        controller.strowalletCardModel.data.cardBasicInfo.cardCreateLimit;
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.marginSizeVertical * 0.6,
        ),
        children: [
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: Dimensions.marginSizeHorizontal * 0.8,
            ),
            padding: EdgeInsets.all(Dimensions.paddingSize),
            decoration: BoxDecoration(
              color: Get.isDarkMode
                  ? CustomColor.primaryBGDarkColor
                  : CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
              border: Border.all(
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.08)
                    : CustomColor.borderLightColor,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: Dimensions.iconSizeLarge * 2.6,
                  height: Dimensions.iconSizeLarge * 2.6,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.06)
                        : CustomColor.kDarkBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_card_outlined,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeLarge * 1.2,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 0.9),
                CustomTitleHeadingWidget(
                  text: Strings.noVirtualCardYet,
                  textAlign: TextAlign.center,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading3TextStyle
                              : CustomStyle.lightHeading3TextStyle)
                          .copyWith(fontWeight: FontWeight.w700),
                ),
                verticalSpace(Dimensions.heightSize * 0.5),
                CustomTitleHeadingWidget(
                  text: Strings.noVirtualCardHint,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  style:
                      (Get.isDarkMode
                              ? CustomStyle.darkHeading5TextStyle
                              : CustomStyle.lightHeading5TextStyle)
                          .copyWith(
                            color: Get.isDarkMode
                                ? CustomColor.primaryDarkTextColor.withValues(
                                    alpha: 0.6,
                                  )
                                : CustomColor.primaryLightTextColor.withValues(
                                    alpha: 0.55,
                                  ),
                          ),
                ),
                verticalSpace(Dimensions.heightSize * 0.4),
                // Card allowance as a quiet caption — informative without
                // competing with the title or the CTA.
                TitleHeading5Widget(
                  text:
                      '${Get.find<LanguageController>().getTranslation(Strings.myCard)} 0/$cardLimit',
                  fontWeight: FontWeight.w500,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.45)
                      : CustomColor.primaryLightTextColor.withValues(
                          alpha: 0.45,
                        ),
                ),
                verticalSpace(Dimensions.heightSize * 1.2),
                PrimaryButton(
                  title: Strings.createCard,
                  onPressed: () {
                    Get.toNamed(Routes.crateStrowalletScreen);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
