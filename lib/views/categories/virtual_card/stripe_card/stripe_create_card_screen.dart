import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../controller/categories/virtual_card/stripe_card/stripe_card_controller.dart';
import '../../../../custom_assets/assets.gen.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/bottom_navbar/categorie_widget.dart';
import '../../../../widgets/inputs/input_with_text.dart';
import '../../../../widgets/others/flip_card_widget.dart';
import '../../../set_up_pin/controller/set_up_pin_controller.dart';

class StripeCreateCardScreen extends StatelessWidget {
  const StripeCreateCardScreen({super.key, required this.controller});
  final StripeCardController controller;

  // Wise-style muted secondary text (labels/hints).
  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => controller.isLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.7),
      children: [
        _imageWidget(context),
        _cardLimitShow(),
        if (controller.stripeCardModel.data.myCard.isNotEmpty)
          _makeDefaultWidget(context),
        _inputFields(context),
        _limitBalance(context),
        _chargeWidget(context),
        _buttonWidget(context),
      ],
    );
  }

  CrateFlipCardWidget _imageWidget(BuildContext context) {
    return CrateFlipCardWidget(
      title: Strings.visa,
      availableBalance: Strings.cardHolder,
      cardNumber: 'xxxx xxxx xxxx xxxx',
      expiryDate: 'xx/xx',
      balance: 'xx',
      validAt: 'xx',
      cvv: 'xxx',
      logo: Assets.logo.logo.path,
      isNetworkImage: false,
    );
  }

  Container _makeDefaultWidget(BuildContext context) {
    final data = controller.stripeCardModel.data.myCard;
    return Container(
      margin: EdgeInsets.only(
          bottom: Dimensions.marginSizeVertical * 0.2,
          top: Dimensions.marginSizeVertical * 0.2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Obx(
            () => controller.isMakeDefaultLoading
                ? const CustomLoadingAPI()
                : CategoriesWidget(
                    icon: Assets.icon.fund,
                    text: data.first.isDefault
                        ? Strings.removeDefault
                        : Strings.makeDefault,
                    onTap: () {
                      controller.makeCardDefaultProcess(data.first.cardId);
                    }),
          ),
        ],
      ),
    );
  }

  Container _inputFields(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.paddingSize),
      child: InputWithText(
        controller: controller.fundAmountController,
        hint: Strings.zero00,
        label: Strings.fundAmount,
        suffixText: controller.stripeCardModel.data.baseCurr,
        onChanged: (value) {
          controller.getStripeCardInfo();
        },
      ),
    );
  }

  // Limit / balance info card — Wise white/dark surface + soft border.
  Container _limitBalance(BuildContext context) {
    var userData = controller.stripeCardModel.data.userWallet;
    var limitData = controller.stripeCardModel.data.cardCharge;
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 0.3,
        bottom: Dimensions.marginSizeVertical,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.35,
      ),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _infoRow(
            Strings.limit,
            "${limitData.minLimit} ${userData!.first.currency.code} - ${limitData.maxLimit} ${userData.first.currency.code}",
          ),
          Divider(
            height: Dimensions.heightSize,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor.withValues(alpha: 0.7),
          ),
          _infoRow(
            Strings.balance,
            "${userData.first.balance} ${userData.first.currency.code}",
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.7),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(text: label, color: _mutedColor),
          Flexible(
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

  // Review breakdown card — charge then emphasized total-pay row.
  Widget _chargeWidget(BuildContext context) {
    var userData = controller.stripeCardModel.data.userWallet;
    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.marginSizeVertical),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.4,
      ),
      decoration: _cardDecoration,
      child: Column(
        children: [
          TitleHeading4Widget(
            text: Strings.reviewPayment,
            fontWeight: FontWeight.w700,
            color: _valueColor,
          ),
          verticalSpace(Dimensions.heightSize * 0.5),
          Obx(
            () => _breakdownRow(
              Strings.totalCharge,
              "${controller.totalCharge.value} ${userData!.first.currency.code}",
            ),
          ),
          Divider(
            height: Dimensions.heightSize,
            thickness: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor.withValues(alpha: 0.7),
          ),
          Obx(
            () => _breakdownRow(
              Strings.totalPay,
              "${controller.totalPay.value} ${userData!.first.currency.code}",
              emphasized: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _breakdownRow(String label, String value, {bool emphasized = false}) {
    final emphasizedColor = Get.isDarkMode
        ? CustomColor.brightGreenColor
        : CustomColor.primaryLightColor;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.heightSize * (emphasized ? 0.6 : 0.5),
      ),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: label,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized ? emphasizedColor : _mutedColor,
          ),
          Flexible(
            child: TitleHeading4Widget(
              text: value,
              textAlign: TextAlign.right,
              fontSize: emphasized
                  ? Dimensions.headingTextSize3
                  : Dimensions.headingTextSize4,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              color: emphasized ? emphasizedColor : _valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Dimensions.paddingSize * 1.4),
      child: Obx(
        () => controller.isBuyCardLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.confirm,
                onPressed: () {
                  Get.find<SetUpPinController>().showPinDialog(context,
                      onSuccess: () {
                    controller.buyCardProcess(context);
                  });
                  // double amount =
                  //     double.parse(controller.fundAmountController.text);
                  // if (data.minLimit >= amount && data.maxLimit >= amount) {
                  //   controller.buyCardProcess(context);
                  // } else {
                  //   CustomSnackBar.error(Strings.pleaseFollowTheLimit);
                  // }
                },
              ),
      ),
    );
  }

  Padding _cardLimitShow() {
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.paddingVerticalSize * 0.3),
      child: Row(
        mainAxisAlignment: mainCenter,
        children: [
          const TitleHeading3Widget(text: Strings.myCard),
          horizontalSpace(Dimensions.widthSize * 0.4),
          TitleHeading3Widget(
              text:
                  '${controller.stripeCardModel.data.myCard.length}/${controller.stripeCardModel.data.cardBasicInfo.cardCreateLimit}'),
        ],
      ),
    );
  }
}
