import 'package:qrpay/backend/local_storage/local_storage.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/shimmer/app_shimmer.dart';

import '../../../routes/routes.dart';
import '../../../utils/basic_screen_imports.dart';
import '../../backend/model/gift_card/gift_card_list_model.dart';
import '../../controller/gift_card/all_gift_card_controller.dart';
import '../../widgets/appbar/appbar_widget.dart';
import '../../widgets/dropdown/custom_dropdown_menu.dart';
import '../../widgets/text_labels/title_heading5_widget.dart';

class AllGiftCardScreen extends StatelessWidget {
  AllGiftCardScreen({super.key});
  final controller = Get.put(AllGiftCardController());

  bool get _isDark => Get.isDarkMode;

  Color get _secondaryColor => _isDark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDark
          ? CustomColor.primaryDarkScaffoldBackgroundColor
          : CustomColor.whiteColor,
      appBar: AppBarWidget(text: Strings.giftCards.tr),
      body: _bodyWidget(context),
    );
  }

  Obx _bodyWidget(BuildContext context) {
    return Obx(
      () => Container(
        margin: EdgeInsets.symmetric(
          horizontal: Dimensions.marginSizeHorizontal * 0.8,
        ),
        child: Column(
          children: [
            _selectCountryWidget(context),
            if (controller.isLoading) ...[
              const Expanded(child: ShimmerLoadingList()),
            ] else ...[
              Expanded(
                child: RefreshIndicator(
                  color: CustomColor.primaryLightColor,
                  onRefresh: () => controller.giftCardListModelProcess(),
                  child: controller.historyList.isEmpty
                      ? _emptyWidget(context)
                      : GridView.builder(
                          controller: controller.scrollController,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.only(
                            top: Dimensions.heightSize * 0.4,
                            bottom: Dimensions.heightSize * 2,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: Dimensions.heightSize,
                            crossAxisSpacing: Dimensions.widthSize * 1.2,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: controller.historyList.length,
                          itemBuilder: (context, index) =>
                              _productCard(controller.historyList[index]),
                        ),
                ),
              ),
            ],
            Obx(
              () => controller.isMoreLoading
                  ? Padding(
                      padding:
                          EdgeInsets.only(bottom: Dimensions.heightSize * 0.5),
                      child: CircularProgressIndicator(
                        color: CustomColor.primaryLightColor,
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _productCard(Datum product) {
    return InkWell(
      borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
      onTap: () {
        LocalStorages.saveProductId(id: product.productId.toString());
        Get.toNamed(Routes.createGiftCardScreen);
      },
      child: Container(
        padding: EdgeInsets.all(Dimensions.paddingSize * 0.5),
        decoration: BoxDecoration(
          color:
              _isDark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor,
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          border: Border.all(
            color: _isDark
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: crossStart,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(Dimensions.paddingSize * 0.3),
                decoration: BoxDecoration(
                  color: _isDark
                      ? CustomColor.whiteColor.withValues(alpha: 0.04)
                      : CustomColor.primaryLightScaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                ),
                alignment: Alignment.center,
                child: AppNetworkImage(
                  url: product.logoUrls.isNotEmpty
                      ? product.logoUrls.first
                      : '',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            verticalSpace(Dimensions.heightSize * 0.8),
            TitleHeading4Widget(
              text: product.productName,
              fontWeight: FontWeight.w700,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
              color:
                  _isDark ? CustomColor.whiteColor : CustomColor.primaryTextColor,
            ),
            verticalSpace(Dimensions.heightSize * 0.2),
            TitleHeading5Widget(
              text: product.country.name,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
              color: _secondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyWidget(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        verticalSpace(Dimensions.marginSizeVertical * 4),
        Icon(
          Icons.card_giftcard_rounded,
          size: Dimensions.iconSizeLarge * 3,
          color: _isDark
              ? CustomColor.whiteColor.withValues(alpha: 0.2)
              : CustomColor.borderLightColor,
        ),
        verticalSpace(Dimensions.heightSize),
        Center(
          child: TitleHeading4Widget(
            text: Strings.giftCards,
            fontWeight: FontWeight.w600,
            color: _secondaryColor,
          ),
        ),
      ],
    );
  }

  Column _selectCountryWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        verticalSpace(Dimensions.heightSize),
        TitleHeading4Widget(
          text: Strings.country,
          fontWeight: FontWeight.w600,
        ),
        verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
        CustomDropdownMenu<CountryElement>(
          showSearchField: true,
          itemsList: controller.countryList,
          onChanged: (value) {
            controller.selectedCountry.value = value!.name;
            controller.selectedCountryCode.value = value.iso2;
            controller.giftCardListModelProcess();
          },
          selectMethod: controller.selectedCountry,
        ),
        verticalSpace(Dimensions.heightSize * 1.2),
      ],
    );
  }
}
