import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/dropdown/custom_dropdown_menu.dart';

import '../../../utils/basic_screen_imports.dart';
import '../../backend/model/gift_card/gift_details_model.dart';
import '../../controller/gift_card/create_gift_card_controller.dart';
import '../set_up_pin/controller/set_up_pin_controller.dart';
import '../../widgets/inputs/primary_text_input_widget.dart';
import '../../widgets/others/app_network_image.dart';
import '../../widgets/text_labels/title_heading5_widget.dart';

class CreateGiftCardScreen extends StatelessWidget {
  CreateGiftCardScreen({super.key});
  final controller = Get.put(CreateGiftCardController());

  bool get _isDark => Get.isDarkMode;

  Color get _headingColor =>
      _isDark ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  Color get _secondaryColor => _isDark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _cardColor =>
      _isDark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor;

  Color get _borderColor => _isDark
      ? CustomColor.whiteColor.withValues(alpha: 0.08)
      : CustomColor.borderLightColor;

  Color get _emphasisColor =>
      _isDark ? CustomColor.brightGreenColor : CustomColor.primaryLightColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDark
          ? CustomColor.primaryDarkScaffoldBackgroundColor
          : CustomColor.whiteColor,
      appBar: const AppBarWidget(text: Strings.giftCardDetails),
      body: Obx(
        () => controller.isLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context),
      ),
    );
  }

  Container _bodyWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.8,
      ),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          verticalSpace(Dimensions.heightSize),
          _productHeaderWidget(context),
          verticalSpace(Dimensions.heightSize * 1.4),
          _amountWidget(context),
          _quantityWidget(context),
          _receiverEmailWidget(context),
          _countryDropDownWidget(context),
          _phoneNumberWidget(context),
          _fromNameWidget(context),
          _userWalletWidget(context),
          _reviewWidget(context),
          _buttonWidget(context),
          verticalSpace(Dimensions.heightSize),
        ],
      ),
    );
  }

  // Product identity card: logo + name + country — reads already-parsed
  // fields from the gift-card details model.
  Widget _productHeaderWidget(BuildContext context) {
    final product = controller.giftCardDetailsModel.data.product;
    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.55),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: Dimensions.iconSizeLarge * 2.8,
            height: Dimensions.iconSizeLarge * 2.8,
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.28),
            decoration: BoxDecoration(
              color: _isDark
                  ? CustomColor.whiteColor.withValues(alpha: 0.04)
                  : CustomColor.primaryLightScaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(Dimensions.radius),
            ),
            alignment: Alignment.center,
            child: AppNetworkImage(
              url: product.logoUrls.isNotEmpty ? product.logoUrls.first : '',
              fit: BoxFit.contain,
            ),
          ),
          horizontalSpace(Dimensions.widthSize * 1.3),
          Expanded(
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                TitleHeading2Widget(
                  text: product.productName,
                  fontSize: Dimensions.headingTextSize3,
                  fontWeight: FontWeight.w800,
                  maxLines: 2,
                  textOverflow: TextOverflow.ellipsis,
                  color: _headingColor,
                ),
                verticalSpace(Dimensions.heightSize * 0.25),
                TitleHeading5Widget(
                  text: product.country.name,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                  color: _secondaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.marginBetweenInputTitleAndBox),
      child: TitleHeading4Widget(
        text: text,
        fontWeight: FontWeight.w600,
        color: _headingColor,
      ),
    );
  }

  Padding _amountWidget(BuildContext context) {
    final product = controller.giftCardDetailsModel.data.product;
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: Column(
        crossAxisAlignment: crossStart,
        mainAxisSize: mainMin,
        children: [
          if (product.denominationType == 'FIXED') ...[
            _sectionLabel(Strings.amount),
            Wrap(
              spacing: Dimensions.widthSize * 0.8,
              runSpacing: Dimensions.heightSize * 0.6,
              children: List.generate(
                product.fixedRecipientDenominations.length,
                (index) {
                  final selected = controller.selectedIndex.value == index;
                  return InkWell(
                    borderRadius:
                        BorderRadius.circular(Dimensions.radius * 1.2),
                    onTap: () {
                      controller.selectedIndex.value = index;
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingHorizontalSize * 0.7,
                        vertical: Dimensions.paddingVerticalSize * 0.35,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? CustomColor.primaryLightColor
                            : CustomColor.transparent,
                        borderRadius:
                            BorderRadius.circular(Dimensions.radius * 1.2),
                        border: Border.all(
                          color: selected
                              ? CustomColor.primaryLightColor
                              : _borderColor,
                        ),
                      ),
                      child: TitleHeading3Widget(
                        text: product
                            .fixedRecipientDenominations[index]
                            .toString(),
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? CustomColor.whiteColor
                            : _emphasisColor,
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            PrimaryTextInputWidget(
              controller: controller.amountController,
              labelText: Strings.amount,
              hint: Strings.amount,
              keyboardType: TextInputType.number,
              onChanged: (v) {
                controller.selectedAmount.value = v;
              },
            ),
          ],
        ],
      ),
    );
  }

  Padding _quantityWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: PrimaryTextInputWidget(
        controller: controller.quantityController,
        labelText: Strings.quantity,
        hint: Strings.quantity,
        keyboardType: TextInputType.number,
        onChanged: (v) {
          controller.quantityInput.value = v;
        },
      ),
    );
  }

  Padding _receiverEmailWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: PrimaryTextInputWidget(
        hint: Strings.receiverEmail,
        controller: controller.receiverEmailController,
        labelText: Strings.receiverEmail,
        keyboardType: TextInputType.emailAddress,
      ),
    );
  }

  Padding _phoneNumberWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: PrimaryTextInputWidget(
        controller: controller.phoneNumberController,
        labelText: Strings.phoneNumber,
        hint: Strings.phoneNumber,
        keyboardType: TextInputType.phone,
        prefixIcon: Container(
          margin: EdgeInsets.only(right: Dimensions.widthSize * 0.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Dimensions.radius * 1.2),
              bottomLeft: Radius.circular(Dimensions.radius * 1.2),
            ),
            color: CustomColor.primaryLightColor,
          ),
          child: Row(
            mainAxisAlignment: mainCenter,
            mainAxisSize: mainMin,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.marginSizeHorizontal * 0.65,
                ),
                child: Obx(
                  () => TitleHeading3Widget(
                    text: controller.mobileCode.value,
                    color: CustomColor.whiteColor,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Padding _fromNameWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: PrimaryTextInputWidget(
        controller: controller.fromNameController,
        labelText: Strings.fromName,
        hint: Strings.fromName,
        keyboardType: TextInputType.text,
      ),
    );
  }

  Padding _countryDropDownWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          _sectionLabel(Strings.country),
          CustomDropdownMenu<CountryElement>(
            itemsList: controller.countryList,
            showSearchField: true,
            onChanged: (value) {
              controller.selectedCountry.value = value!.name;
              controller.selectedCountryCode.value = value.iso2;
              controller.mobileCode.value = value.mobileCode;
            },
            selectMethod: controller.selectedCountry,
          ),
        ],
      ),
    );
  }

  Padding _userWalletWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          _sectionLabel(Strings.wallet),
          CustomDropdownMenu<UserWallet>(
            itemsList: controller.userWalletList,
            onChanged: (value) {
              controller.selectedWalletName.value = value!.name;
              controller.selectedCountryCode.value = value.currencyCode;
            },
            selectMethod: controller.selectedWalletName,
          ),
        ],
      ),
    );
  }

  // Wise-style "Review Payment" breakdown: unit price, quantity, fees and an
  // emphasized estimated total. Values are computed from already-parsed
  // fields for display only and never touch the purchase request body.
  Widget _reviewWidget(BuildContext context) {
    return Obx(() {
      final unit = _unitPrice();
      if (unit <= 0) return const SizedBox();
      final qty = _quantity();
      final subtotal = unit * qty;
      final charge = _charge(subtotal);
      final total = subtotal + charge;
      final currency = controller.selectedWalletCurrency.value;

      return Padding(
        padding: EdgeInsets.only(
          top: Dimensions.heightSize * 0.4,
          bottom: Dimensions.heightSize,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSize * 0.66,
            vertical: Dimensions.paddingSize * 0.4,
          ),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.3),
                  child: TitleHeading4Widget(
                    text: Strings.reviewPayment,
                    fontWeight: FontWeight.w700,
                    color: _headingColor,
                  ),
                ),
              ),
              _reviewRow(
                Strings.amount,
                _money(unit, currency),
              ),
              _reviewRow(
                Strings.quantity,
                qty.toString(),
              ),
              _reviewRow(
                Strings.feesAndCharges,
                _money(charge, currency),
              ),
              Divider(
                height: Dimensions.heightSize * 1.4,
                thickness: 1,
                color: _borderColor,
              ),
              _reviewRow(
                Strings.youPay,
                _money(total, currency),
                emphasized: true,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _reviewRow(String label, String value, {bool emphasized = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.heightSize * (emphasized ? 0.55 : 0.45),
      ),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: label,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized ? _emphasisColor : _secondaryColor,
          ),
          Flexible(
            child: TitleHeading2Widget(
              text: value,
              textAlign: TextAlign.right,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
              fontSize: emphasized
                  ? Dimensions.headingTextSize3 * 1.05
                  : Dimensions.headingTextSize4,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              color: emphasized ? _emphasisColor : _headingColor,
            ),
          ),
        ],
      ),
    );
  }

  num _unitPrice() {
    final product = controller.giftCardDetailsModel.data.product;
    if (product.denominationType == 'FIXED') {
      final denominations = product.fixedRecipientDenominations;
      final idx = controller.selectedIndex.value;
      if (idx < 0 || idx >= denominations.length) return 0;
      return num.tryParse(denominations[idx].toString()) ?? 0;
    }
    return num.tryParse(controller.selectedAmount.value) ?? 0;
  }

  int _quantity() {
    final raw = controller.quantityInput.value.isNotEmpty
        ? controller.quantityInput.value
        : controller.quantityController.text;
    final q = int.tryParse(raw) ?? 1;
    return q < 1 ? 1 : q;
  }

  double _charge(num subtotal) {
    final cardCharge = controller.giftCardDetailsModel.data.cardCharge;
    final fixed = double.tryParse(cardCharge.fixedCharge) ?? 0;
    final percent = double.tryParse(cardCharge.percentCharge) ?? 0;
    return fixed + subtotal * percent / 100;
  }

  String _money(num value, String currency) {
    final amount = value.toStringAsFixed(2);
    return currency.isEmpty ? amount : '$amount $currency';
  }

  Obx _buttonWidget(BuildContext context) {
    return Obx(
      () => controller.isBuyLoading
          ? const CustomLoadingAPI()
          : Padding(
              padding: EdgeInsets.symmetric(
                vertical: Dimensions.marginSizeVertical * 0.5,
              ),
              child: PrimaryButton(
                title: Strings.buyNow,
                onPressed: () {
                  // Verify the wallet PIN right before the purchase.
                  Get.find<SetUpPinController>().showPinDialog(context,
                      onSuccess: () {
                    controller.createGiftCardApi();
                  });
                },
              ),
            ),
    );
  }
}
