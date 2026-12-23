import 'package:qrpay/widgets/shimmer/app_shimmer.dart';

import '../../../utils/basic_screen_imports.dart';
import '../../../utils/responsive_layout.dart';
import '../../controller/gift_card/gift_card_controller.dart';
import '../../routes/routes.dart';
import '../../widgets/appbar/appbar_widget.dart';
import '../../widgets/gift_card/gift_card_log.dart';
import '../../widgets/text_labels/title_heading5_widget.dart';

class GiftCardScreen extends StatelessWidget {
  GiftCardScreen({super.key});
  final controller = Get.put(GiftCardController());
  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: SafeArea(
        child: Scaffold(
          backgroundColor: Get.isDarkMode
              ? CustomColor.primaryDarkScaffoldBackgroundColor
              : CustomColor.whiteColor,
          appBar: AppBarWidget(
            text: Strings.giftCard.tr,
          ),
          floatingActionButton: _giftCardAddButton(context),
          body: Obx(
            () => controller.isLoading
                ? const ShimmerLoadingList()
                : _bodyWidget(context),
          ),
        ),
      ),
    );
  }

  RefreshIndicator _bodyWidget(BuildContext context) {
    final giftCards = controller.myGiftCardModel.data.giftCards;
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      onRefresh: () async {
        controller.getMyCardInfoApi();
      },
      child: giftCards.isEmpty
          ? _emptyWidget(context)
          : ListView(
              padding: EdgeInsets.fromLTRB(
                Dimensions.marginSizeHorizontal * 0.8,
                Dimensions.heightSize,
                Dimensions.marginSizeHorizontal * 0.8,
                Dimensions.heightSize * 6,
              ),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              children: [
                TitleHeading5Widget(
                  text: Strings.giftCards,
                  fontWeight: FontWeight.w600,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                      : CustomColor.primaryLightTextColor
                          .withValues(alpha: 0.55),
                ),
                verticalSpace(Dimensions.heightSize),
                ...List.generate(
                  giftCards.length,
                  (index) => GiftCardLog(giftCard: giftCards[index]),
                ),
              ],
            ),
    );
  }

  Widget _emptyWidget(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        verticalSpace(Dimensions.marginSizeVertical * 5),
        Icon(
          Icons.card_giftcard_rounded,
          size: Dimensions.iconSizeLarge * 3,
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.2)
              : CustomColor.borderLightColor,
        ),
        verticalSpace(Dimensions.heightSize),
        Center(
          child: TitleHeading4Widget(
            text: Strings.giftCards,
            fontWeight: FontWeight.w600,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }

  Widget _giftCardAddButton(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        Get.toNamed(Routes.allGiftCardScreen);
      },
      elevation: 0,
      backgroundColor: CustomColor.primaryLightColor,
      foregroundColor: CustomColor.whiteColor,
      icon: const Icon(Icons.add_rounded),
      label: TitleHeading4Widget(
        text: Strings.buyNow,
        fontWeight: FontWeight.w700,
        color: CustomColor.whiteColor,
      ),
    );
  }
}
