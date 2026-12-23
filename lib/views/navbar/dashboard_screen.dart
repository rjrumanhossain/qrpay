import 'package:intl/intl.dart';
import 'package:qrpay/controller/navbar/dashboard_controller.dart';
import 'package:qrpay/utils/basic_screen_imports.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/bottom_navbar/categorie_widget.dart';
import 'package:qrpay/widgets/shimmer/app_shimmer.dart';

import '../../backend/model/bottom_navbar_model/dashboard_model.dart';
import '../transaction_details/widget/transaction_details_sheet.dart';
import '../../backend/utils/no_data_widget.dart';
import '../../custom_assets/assets.gen.dart';
import '../../widgets/bottom_navbar/transaction_history_widget.dart';
import '../set_up_pin/controller/set_up_pin_controller.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final controller = Get.find<DashBoardController>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(body: _bodyWidget(context)),
    );
  }

  StreamBuilder<DashboardModel> _bodyWidget(BuildContext context) {
    return StreamBuilder<DashboardModel>(
      stream: controller.getDashboardDataStream(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Stack(
            children: [
              // Pull-to-refresh on the balance/categories area: fetches the
              // dashboard immediately instead of waiting for the next poll.
              RefreshIndicator(
                color: CustomColor.primaryLightColor,
                backgroundColor: Get.isDarkMode
                    ? CustomColor.primaryBGDarkColor
                    : CustomColor.whiteColor,
                onRefresh: () => controller.getDashboardData(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  children: [
                    _appBarContainer(context),
                    _categoriesWidget(context),
                  ],
                ),
              ),
              _draggableSheet(context)
            ],
          );
        }
        // No data yet: reactive error state while polls fail (the stream
        // keeps retrying every ~2s and recovers on its own), else shimmer.
        return Obx(
          () => controller.dashboardStreamError.value
              ? _errorStateWidget(context)
              : _loadingShimmer(context),
        );
      },
    );
  }

  // Wise-style error state (translated + humanized fallback), with
  // pull-to-refresh as a manual retry on top of the auto-polling.
  Widget _errorStateWidget(BuildContext context) {
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        try {
          await controller.getDashboardData();
        } catch (_) {
          // Still failing — the error state stays; the stream keeps retrying.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.32),
          _errorContentWidget(context),
        ],
      ),
    );
  }

  Widget _errorContentWidget(BuildContext context) {
    return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                    Icons.wifi_off_rounded,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeLarge * 1.2,
                  ),
                ),
                verticalSpace(Dimensions.heightSize * 0.9),
                TitleHeading4Widget(
                  text: Strings.somethingWentWrong,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                      : CustomColor.primaryLightTextColor
                          .withValues(alpha: 0.55),
                ),
              ],
            ),
          );
  }

  // Skeleton shown while the dashboard data is loading — mirrors the real
  // layout (balance header + category grid + transaction list) using the
  // shared shimmer design. The dashboard stream auto-refreshes every couple of
  // seconds, so no pull-to-refresh is needed here.
  Widget _loadingShimmer(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Balance block (label + oversized figure, left-aligned like the
          // real Wise-style header)
          Padding(
            padding: EdgeInsets.only(
              left: Dimensions.paddingSize,
              right: Dimensions.paddingSize,
              top: Dimensions.heightSize,
              bottom: Dimensions.heightSize * 1.5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                    width: size.width * 0.3, height: Dimensions.heightSize),
                SizedBox(height: Dimensions.heightSize * 0.6),
                ShimmerBox(
                    width: size.width * 0.55,
                    height: Dimensions.heightSize * 2.6),
              ],
            ),
          ),
          SizedBox(height: Dimensions.heightSize * 0.5),
          // Category grid block
          GridView.count(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingHorizontalSize * 0.5,
            ),
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: Dimensions.widthSize,
            mainAxisSpacing: Dimensions.heightSize,
            shrinkWrap: true,
            childAspectRatio: 0.8,
            children: List.generate(
              8,
              (_) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerBox(
                    width: Dimensions.widthSize * 4.5,
                    height: Dimensions.widthSize * 4.5,
                    shape: BoxShape.circle,
                  ),
                  SizedBox(height: Dimensions.heightSize * 0.5),
                  ShimmerBox(
                    width: Dimensions.widthSize * 5,
                    height: Dimensions.heightSize * 0.8,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: Dimensions.heightSize * 1.5),
          // Transaction list block
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingHorizontalSize * 0.6,
            ),
            child: Column(
              children: List.generate(
                4,
                (_) => Padding(
                  padding: EdgeInsets.only(bottom: Dimensions.heightSize),
                  child: Row(
                    children: [
                      ShimmerBox(
                        width: Dimensions.widthSize * 4,
                        height: Dimensions.widthSize * 4,
                        shape: BoxShape.circle,
                      ),
                      SizedBox(width: Dimensions.widthSize),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(
                              width: double.infinity,
                              height: Dimensions.heightSize * 1.1,
                            ),
                            SizedBox(height: Dimensions.heightSize * 0.5),
                            ShimmerBox(
                              width: Dimensions.widthSize * 12,
                              height: Dimensions.heightSize * 0.9,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  DraggableScrollableSheet _draggableSheet(BuildContext context) {
    bool isTablet() {
      return MediaQuery.of(context).size.shortestSide >= 600;
    }

    return DraggableScrollableSheet(
      builder: (_, scrollController) {
        return _transactionWidget(context, scrollController);
      },
      initialChildSize: isTablet() ? 0.60 : 0.50,
      minChildSize: isTablet() ? 0.60 : 0.50,
      maxChildSize: 1,
    );
  }

  // Wise-style balance block: light background, left-aligned label with an
  // oversized near-black figure — no dark slab.
  Container _appBarContainer(BuildContext context) {
    var data = controller.dashBoardModel.data.userWallet;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: Dimensions.paddingSize,
        right: Dimensions.paddingSize,
        top: Dimensions.heightSize,
        bottom: Dimensions.heightSize * 1.5,
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          CustomTitleHeadingWidget(
            text: Strings.currentBalance,
            style: CustomStyle.lightHeading4TextStyle.copyWith(
              fontSize: Dimensions.headingTextSize4,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                  : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.4),
          // Balance figure + show/hide eye toggle (persisted preference).
          Obx(() {
            final bool visible = controller.balanceVisible.value;
            final String shownText =
                "${data.balance.toString()} ${data.currency}";
            final String hiddenText =
                "${'•' * data.balance.toString().length} ${data.currency}";
            final TextStyle balanceStyle =
                CustomStyle.lightHeading1TextStyle.copyWith(
              fontSize: Dimensions.headingTextSize4 * 2.6,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
              color: Get.isDarkMode
                  ? CustomColor.whiteColor
                  : CustomColor.primaryTextColor,
            );
            return Row(
              crossAxisAlignment: crossCenter,
              children: [
                Flexible(
                  // Both states stay in the layout (the inactive one
                  // invisible), so the row width equals the wider of the
                  // two and never shifts when toggling show/hide.
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Opacity(
                        opacity: 0,
                        child: CustomTitleHeadingWidget(
                          text: visible ? hiddenText : shownText,
                          maxLines: 1,
                          textOverflow: TextOverflow.ellipsis,
                          style: balanceStyle,
                        ),
                      ),
                      CustomTitleHeadingWidget(
                        text: visible ? shownText : hiddenText,
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        style: balanceStyle,
                      ),
                    ],
                  ),
                ),
                horizontalSpace(Dimensions.widthSize * 0.8),
                InkWell(
                  borderRadius: BorderRadius.circular(Dimensions.radius * 3),
                  onTap: controller.toggleBalanceVisibility,
                  child: Container(
                    padding: EdgeInsets.all(Dimensions.paddingSize * 0.35),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor.withValues(alpha: 0.06)
                          : CustomColor.kDarkBlue,
                    ),
                    child: Icon(
                      visible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: Dimensions.iconSizeDefault,
                      color: Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Container _categoriesWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 0.5,
        bottom: Dimensions.marginSizeVertical * 0.8,
        right: Dimensions.marginSizeVertical * 0.4,
        left: Dimensions.marginSizeVertical * 0.2,
      ),
      child: GridView.count(
        padding: const EdgeInsets.only(),
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        crossAxisCount: 4,
        crossAxisSpacing: 4.0,
        shrinkWrap: true,
        childAspectRatio: 0.8,
        children: List.generate(
            controller.categoriesData.length > 8
                ? 8
                : controller.categoriesData.length, (index) {
          if (controller.categoriesData.length > 8 && index == 7) {
            return CategoriesWidget(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Get.isDarkMode
                      ? CustomColor.primaryBGDarkColor
                      : CustomColor.whiteColor,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  builder: (BuildContext context) {
                    return Padding(
                      padding: EdgeInsets.only(
                        left: Dimensions.marginSizeHorizontal,
                        right: Dimensions.marginSizeVertical,
                      ),
                      child: Column(
                        mainAxisSize: mainMin,
                        crossAxisAlignment: crossStart,
                        children: [
                          Center(
                            child: Container(
                              width: Dimensions.widthSize * 4,
                              height: 4,
                              margin: EdgeInsets.only(
                                top: Dimensions.heightSize,
                                bottom: Dimensions.heightSize * 0.8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: Get.isDarkMode
                                    ? CustomColor.whiteColor
                                        .withValues(alpha: 0.2)
                                    : CustomColor.borderLightColor,
                              ),
                            ),
                          ),
                          TitleHeading2Widget(
                            text: Strings.more,
                            fontWeight: FontWeight.w800,
                            padding: EdgeInsets.only(
                              bottom: Dimensions.heightSize * 1.2,
                            ),
                          ),
                          GridView.count(
                            padding: const EdgeInsets.only(),
                            physics: const NeverScrollableScrollPhysics(),
                            scrollDirection: Axis.vertical,
                            crossAxisCount: 4,
                            crossAxisSpacing: 4.0,
                            mainAxisSpacing: 10.0,
                            childAspectRatio: 0.8,
                            shrinkWrap: true,
                            children: List.generate(
                              controller.categoriesData.length - 7,
                              (index) {
                                final adjustedIndex = index + 7;
                                return CategoriesWidget(
                                    onTap: () {
                                    // Get.find<SetUpPinController>().showPinDialog(context, onSuccess: (){});
                                    Get.close(1);
                                    Get.find<SetUpPinController>().pinVerificationCheck(
                                        onChecked: controller.categoriesData[adjustedIndex].onTap);
                                  },
                                  
                                  
                                  // onTap: controller
                                  //     .categoriesData[adjustedIndex].onTap,
                                  icon: controller
                                      .categoriesData[adjustedIndex].icon,
                                  text: controller
                                      .categoriesData[adjustedIndex].text,
                                );
                              },
                            ),
                          ),
                          verticalSpace(Dimensions.heightSize)
                        ],
                      ),
                    );
                  },
                );
              },
              icon: Assets.icon.more,
              text: Strings.more,
            );
          }
          return CategoriesWidget(
               onTap: () {
              // Get.find<SetUpPinController>().showPinDialog(context, onSuccess: (){});

              Get.find<SetUpPinController>().pinVerificationCheck(
                  onChecked: controller.categoriesData[index].onTap);
            },
            // onTap: controller.categoriesData[index].onTap,
            icon: controller.categoriesData[index].icon,
            text: controller.categoriesData[index].text,
          );
        }),
      ),
    );
  }

  // Wise-style bottom sheet: clean white surface with a drag handle.
  Widget _transactionWidget(BuildContext context, ScrollController scrollController) {
    var data = controller.dashBoardModel.data.transactions;
    return Container(
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: CustomColor.blackColor.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: data.isEmpty
          ? NoDataWidget(
              title: Strings.noTransaction.tr,
            )
          : ListView(
              padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSize * 0.8),
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // drag handle
                Center(
                  child: Container(
                    width: Dimensions.widthSize * 4,
                    height: 4,
                    margin: EdgeInsets.only(top: Dimensions.heightSize),
                    decoration: BoxDecoration(
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor.withValues(alpha: 0.2)
                          : CustomColor.borderLightColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                CustomTitleHeadingWidget(
                  text: Strings.recentTransactions,
                  padding:
                      EdgeInsets.only(top: Dimensions.heightSize * 1.2),
                  style: Get.isDarkMode
                      ? CustomStyle.darkHeading3TextStyle.copyWith(
                          fontSize: Dimensions.headingTextSize2,
                          fontWeight: FontWeight.w700,
                        )
                      : CustomStyle.lightHeading3TextStyle.copyWith(
                          fontSize: Dimensions.headingTextSize2,
                          fontWeight: FontWeight.w700,
                          color: CustomColor.primaryTextColor,
                        ),
                ),
                verticalSpace(Dimensions.widthSize),
                SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: ListView.builder(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final tx = data[index];
                      return TransactionWidget(
                        status: tx.status,
                        amount: tx.requestAmount!,
                        payable: tx.payable!,
                        title: tx.transactionType!,
                        dateText: DateFormat.d().format(tx.dateTime!),
                        transaction: tx.trx!,
                        monthText: DateFormat.MMM().format(tx.dateTime!),
                        onTap: () => TransactionDetailsSheet.show(
                          trx: tx.trx ?? '',
                          typeTitle: tx.transactionType ?? '',
                          status: tx.status,
                          dateTime: tx.dateTime,
                          rows: [
                            MapEntry(Strings.transactionId.translation,
                                tx.trx ?? ''),
                            MapEntry(Strings.transactionType.translation,
                                tx.transactionType ?? ''),
                            MapEntry(Strings.amount.translation,
                                tx.requestAmount ?? ''),
                            MapEntry(Strings.payableAmount.translation,
                                tx.payable ?? ''),
                            if ((tx.remark ?? '').isNotEmpty)
                              MapEntry(Strings.remark.translation,
                                  tx.remark ?? ''),
                            MapEntry(Strings.status.translation,
                                tx.status ?? ''),
                            MapEntry(Strings.timeAndDate.translation,
                                TransactionDetailsSheet.formatDate(
                                    tx.dateTime)),
                          ],
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
    );
  }
}
