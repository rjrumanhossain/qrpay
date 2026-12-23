import '../../../../controller/categories/virtual_card/stripe_card/stripe_details_controller.dart';
import '../../../../widgets/shimmer/app_shimmer.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../utils/custom_switch_loading_api.dart';
import '../../../../utils/responsive_layout.dart';
import '../../../../widgets/appbar/appbar_widget.dart';

class StripeCardDetailsScreen extends StatelessWidget {
  StripeCardDetailsScreen({super.key});
  final controller = Get.put(StripeCardDetailsController());

  Null get payload => null;

  // Wise-style muted secondary text (labels/hints).
  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  // Near-black bold value color.
  Color get _valueColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor
      : CustomColor.primaryTextColor;

  // Standard Wise card surface.
  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      );

  Color get _dividerColor => Get.isDarkMode
      ? CustomColor.whiteColor.withValues(alpha: 0.08)
      : CustomColor.borderLightColor.withValues(alpha: 0.7);

  @override
  Widget build(
    BuildContext context,
  ) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        backgroundColor: Get.isDarkMode
            ? CustomColor.primaryDarkScaffoldBackgroundColor
            : CustomColor.primaryLightScaffoldBackgroundColor,
        appBar: const AppBarWidget(text: Strings.details),
        body: Obx(
          () => controller.isLoading
              ? const ShimmerLoadingList()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  Padding _bodyWidget(
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.9,
      ),
      child: Column(
        children: [
          _cardDetailsWidget(context),
        ],
      ),
    );
  }

  Container _cardDetailsWidget(BuildContext context) {
    var myCards = controller.cardDetailsModel.data.cardDetails;

    final cardNumberValue = controller.isShowSensitive.value
        ? controller.cardPlan.value
        : myCards.cardPan;
    final cvcValue = controller.isShowSensitive.value
        ? controller.cardCVC.value
        : myCards.cvv;

    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize * 0.6),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.paddingSize * 0.8,
              bottom: Dimensions.paddingSize * 0.4,
              left: Dimensions.paddingSize * 0.8,
              right: Dimensions.paddingSize * 0.8,
            ),
            child: TitleHeading3Widget(
              text: Strings.cardInformation,
              textAlign: TextAlign.left,
              fontWeight: FontWeight.w700,
              color: _valueColor,
            ),
          ),
          Divider(height: 1, color: _dividerColor),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.8,
              vertical: Dimensions.paddingSize * 0.2,
            ),
            child: Column(
              children: [
                _metaRow(Strings.cardHolder, myCards.cardHolder),
                _rowDivider(),
                _metaRow(Strings.currency, myCards.currency),
                _rowDivider(),
                _metaRow(Strings.cardType, myCards.type),
                _rowDivider(),
                _metaRow(Strings.cardNumber, cardNumberValue),
                _rowDivider(),
                _metaRow(Strings.cvc, cvcValue),
                _rowDivider(),
                _metaRow(Strings.expiration,
                    "${myCards.expiryMonth}/${myCards.expiryYear}"),
                _rowDivider(),
                _metaRow(Strings.brand, myCards.brand),
                _rowDivider(),
                _revealRow(),
                _rowDivider(),
                _freezeRow(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Detail-row pattern: muted label left, near-black bold value right.
  Widget _metaRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.85),
      child: Row(
        crossAxisAlignment: crossStart,
        children: [
          Expanded(
            flex: 4,
            child: TitleHeading4Widget(
              text: label,
              fontSize: Dimensions.headingTextSize4,
              color: _mutedColor,
            ),
          ),
          Expanded(
            flex: 6,
            child: TitleHeading4Widget(
              text: value,
              textAlign: TextAlign.right,
              fontWeight: FontWeight.w700,
              color: _valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowDivider() => Divider(height: 1, color: _dividerColor);

  Widget _revealRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.65),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: Strings.revealDetails,
            color: _mutedColor,
          ),
          Obx(
            () => controller.isLoading || controller.isSensitiveLoading
                ? CustomSwitchLoading(
                    color: CustomColor.primaryLightColor,
                  )
                : InkWell(
                    onTap: () {
                      controller.isShowSensitive.value =
                          !controller.isShowSensitive.value;
                      if (controller.isShowSensitive.value == false) {
                        controller.getCardDetailsData();
                      } else {
                        controller.revealShowProcess();
                      }
                    },
                    child: Icon(
                      controller.isShowSensitive.value == false
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _freezeRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.2),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: Strings.freezeCard,
            color: _mutedColor,
          ),
          Obx(
            () => controller.isCardStatusLoading
                ? const CustomSwitchLoading(
                    color: CustomColor.whiteColor,
                  )
                : Switch(
                    activeColor: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    inactiveThumbColor: _mutedColor,
                    value: controller.isSelected.value,
                    onChanged: ((value) {
                      controller.isSelected.value =
                          !controller.isSelected.value;
                      controller.cardToggle;
                    }),
                  ),
          )
        ],
      ),
    );
  }
}
