import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/controller/app_settings/app_settings_controller.dart';
import 'package:qrpay/controller/categories/deposit/deposti_controller.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading4_widget.dart';

import '../../../language/language_controller.dart';
import '../../../language/strings.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../buttons/primary_button.dart';
import '../../text_labels/title_heading5_widget.dart';
import '../limit_with_exchange_rate_widget.dart';

class CustomAmountWidget extends StatelessWidget {
  CustomAmountWidget({
    super.key,
    required this.buttonText,
    required this.onTap,
    required this.isLoading,
  });
  final String buttonText;
  final VoidCallback onTap;
  final controller = Get.put(DepositController());
  final RxBool isLoading;

  // ---- Wise-style palette helpers -----------------------------------------
  bool get _dark => Get.isDarkMode;

  Color get _cardColor =>
      _dark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor;

  Color get _fillColor => _dark
      ? CustomColor.primaryBGDarkColor
      : CustomColor.primaryLightScaffoldBackgroundColor;

  Color get _borderColor => _dark
      ? CustomColor.whiteColor.withValues(alpha: 0.08)
      : CustomColor.borderLightColor;

  Color get _headingColor =>
      _dark ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  Color get _secondaryText => _dark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return _bodyWidget(context);
  }

  // The upper section scrolls; the number keypad and primary CTA stay pinned
  // to the bottom so the action button is always visible on screen.
  Widget _bodyWidget(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.8,
              vertical: Dimensions.marginSizeVertical * 0.6,
            ),
            children: [
              _amountCard(context),
              _availableBalanceWidget(),
              verticalSpace(Dimensions.heightSize),
              _chargeInfoCard(),
              verticalSpace(Dimensions.heightSize * 1.2),
              _sectionLabel(Strings.selectPaymentMethod),
              verticalSpace(Dimensions.heightSize * 0.8),
              _methodSelector(context),
            ],
          ),
        ),
        _pinnedBottom(context),
      ],
    );
  }

  // Pinned keypad + CTA — always visible above the safe-area.
  Widget _pinnedBottom(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: Dimensions.paddingSize * 0.8,
        right: Dimensions.paddingSize * 0.8,
        top: Dimensions.heightSize * 0.6,
        bottom: Dimensions.heightSize * 0.4,
      ),
      decoration: BoxDecoration(
        color: _dark
            ? CustomColor.primaryDarkColor
            : CustomColor.primaryLightScaffoldBackgroundColor,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _customNumKeyBoardWidget(context),
          verticalSpace(Dimensions.heightSize * 0.4),
          _buttonWidget(context),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return TitleHeading4Widget(
      text: text,
      fontWeight: FontWeight.w700,
      color: _headingColor,
    );
  }

  // ---- Amount input (keypad-driven, no system keyboard) --------------------
  Widget _amountCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.7,
      ),
      decoration: BoxDecoration(
        color: _fillColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.8),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: crossCenter,
        children: [
          TitleHeading5Widget(
            text: Strings.amount,
            fontWeight: FontWeight.w600,
            color: _secondaryText,
          ),
          verticalSpace(Dimensions.heightSize * 0.4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: TextFormField(
                  textAlign: TextAlign.center,
                  style: CustomStyle.darkHeading1TextStyle.copyWith(
                    color: _headingColor,
                    fontWeight: FontWeight.w800,
                    fontSize: Dimensions.headingTextSize1 * 1.7,
                  ),
                  // Driven by the on-screen keypad below — never raises the
                  // system keyboard.
                  readOnly: true,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  controller: controller.amountTextController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'(^-?\d*\.?\d*)')),
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (String? value) {
                    if (value!.isEmpty) {
                      return null;
                    } else {
                      return Strings.pleaseFillOutTheField;
                    }
                  },
                  decoration: const InputDecoration(
                    isDense: true,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              horizontalSpace(Dimensions.widthSize),
              _currencyPill(context),
            ],
          ),
        ],
      ),
    );
  }

  // Base-currency selector — Wise-style soft-green pill that opens a clean
  // bottom-sheet picker (matches the payment-method sheet).
  Widget _currencyPill(BuildContext context) {
    return Obx(() {
      return InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radius * 3),
        onTap: () => _openCurrencySheet(context),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.widthSize * 1.3,
            vertical: Dimensions.heightSize * 0.55,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radius * 3),
            color: CustomColor.kDarkBlue,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TitleHeading4Widget(
                text: controller.baseCurrency.value,
                fontWeight: FontWeight.w700,
                color: CustomColor.primaryLightColor,
              ),
              horizontalSpace(Dimensions.widthSize * 0.3),
              Icon(
                Icons.expand_more_rounded,
                color: CustomColor.primaryLightColor,
                size: Dimensions.iconSizeLarge,
              ),
            ],
          ),
        ),
      );
    });
  }

  // Bottom-sheet currency picker with a check on the active currency.
  void _openCurrencySheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radius * 2.2),
          ),
        ),
        padding: EdgeInsets.only(
          top: Dimensions.heightSize * 0.8,
          left: Dimensions.paddingSize * 0.9,
          right: Dimensions.paddingSize * 0.9,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossStart,
            children: [
              Center(
                child: Container(
                  width: Dimensions.widthSize * 4,
                  height: Dimensions.heightSize * 0.5,
                  decoration: BoxDecoration(
                    color: _borderColor,
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                  ),
                ),
              ),
              verticalSpace(Dimensions.heightSize),
              TitleHeading4Widget(
                text: Strings.currency,
                fontWeight: FontWeight.w700,
                color: _headingColor,
              ),
              verticalSpace(Dimensions.heightSize * 0.9),
              Flexible(
                child: Obx(() {
                  final String active = controller.baseCurrency.value;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(bottom: Dimensions.heightSize),
                    itemCount: controller.baseCurrencyList.length,
                    itemBuilder: (context, index) {
                      final String value =
                          controller.baseCurrencyList[index].toString();
                      return _currencyTile(value, value == active);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _currencyTile(String value, bool selected) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.7),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        onTap: () {
          controller.baseCurrency.value = value;
          if (Get.isBottomSheetOpen ?? false) {
            Get.back();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSize * 0.55,
            vertical: Dimensions.paddingSize * 0.5,
          ),
          decoration: BoxDecoration(
            color: selected ? CustomColor.kDarkBlue : _cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
            border: Border.all(
              color: selected ? CustomColor.primaryLightColor : _borderColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: Dimensions.iconSizeLarge * 1.6,
                height: Dimensions.iconSizeLarge * 1.6,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? _cardColor : CustomColor.kDarkBlue,
                  shape: BoxShape.circle,
                ),
                child: CustomTitleHeadingWidget(
                  text: value.isNotEmpty ? value[0] : '?',
                  style: CustomStyle.darkHeading4TextStyle.copyWith(
                    color: CustomColor.primaryLightColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: CustomTitleHeadingWidget(
                  text: value,
                  style: CustomStyle.darkHeading4TextStyle.copyWith(
                    color: selected
                        ? CustomColor.primaryLightColor
                        : _headingColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? CustomColor.primaryLightColor
                    : _secondaryText.withValues(alpha: 0.5),
                size: Dimensions.iconSizeLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // "Available: X USD" wallet-balance hint.
  Widget _availableBalanceWidget() {
    return Obx(() {
      if (controller.baseCurrency.value.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsets.only(top: Dimensions.marginBetweenInputTitleAndBox),
        child: Center(
          child: TitleHeading5Widget(
            text:
                '${Get.find<LanguageController>().getTranslation(Strings.available)}: ${controller.availableBalance.value.toStringAsFixed(2)} ${controller.currencyCode.value}',
            fontWeight: FontWeight.w500,
            color: _secondaryText,
          ),
        ),
      );
    });
  }

  // ---- Fee / exchange-rate / limit summary ---------------------------------
  Widget _chargeInfoCard() {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.7,
          vertical: Dimensions.paddingSize * 0.5,
        ),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          crossAxisAlignment: crossStart,
          children: [
            LimitWithExchangeRateWidget(
              exchangeRate:
                  "1 ${controller.baseCurrency.value} = ${(controller.crypto.value == 1 ? controller.rate.value.toStringAsFixed(8) : controller.rate.value.toStringAsFixed(2))} ${controller.currencyWalletCode.value}",
              fee:
                  "${controller.fee.value} + ${controller.percentCharge.value}% ${controller.currencyWalletCode.value}",
              limit:
                  "${(controller.crypto.value == 1 ? controller.limitMin.value.toStringAsFixed(8) : controller.limitMin.value.toStringAsFixed(2))} ~ ${(controller.crypto.value == 1 ? controller.limitMax.value.toStringAsFixed(8) : controller.limitMax.value.toStringAsFixed(2))} ${controller.currencyCode.value}",
            ),
            _limitRow(
              Strings.remainingDailyLimit,
              "${controller.remainingController.remainingDailyLimit.value} ${controller.baseCurrency.value}",
            ),
            _limitRow(
              Strings.remainingMonthlyLimit,
              "${controller.remainingController.remainingMonthLyLimit.value} ${controller.baseCurrency.value}",
            ),
          ],
        ),
      ),
    );
  }

  Widget _limitRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.heightSize * 0.35),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading5Widget(
            text: label,
            color: _secondaryText,
          ),
          TitleHeading5Widget(
            text: value,
            fontWeight: FontWeight.w600,
            color: _secondaryText,
          ),
        ],
      ),
    );
  }

  // ---- Payment-method selector (compact tile -> searchable bottom sheet) ---
  Widget _methodSelector(BuildContext context) {
    return Obx(() {
      final int selectedId = controller.selectedCurrencyId.value;
      dynamic selected;
      for (final c in controller.currencyList) {
        if (c.id == selectedId) {
          selected = c;
          break;
        }
      }
      final bool hasSelection = selected != null;
      return InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        onTap: () => _openMethodSheet(context),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSize * 0.6,
            vertical: Dimensions.paddingSize * 0.55,
          ),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
            border: Border.all(
              color:
                  hasSelection ? CustomColor.primaryLightColor : _borderColor,
              width: hasSelection ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              if (hasSelection)
                _gatewayLogo(selected)
              else
                Container(
                  width: Dimensions.iconSizeLarge * 2,
                  height: Dimensions.iconSizeLarge * 2,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CustomColor.kDarkBlue,
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeDefault,
                  ),
                ),
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    CustomTitleHeadingWidget(
                      text: hasSelection
                          ? (selected.name ?? '').toString()
                          : Strings.selectPaymentMethod,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                      style: CustomStyle.darkHeading4TextStyle.copyWith(
                        color: _headingColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hasSelection) ...[
                      verticalSpace(Dimensions.heightSize * 0.15),
                      CustomTitleHeadingWidget(
                        text:
                            '${(selected.currencyCode ?? '').toString()}  ·  ${selected.fixedCharge} + ${selected.percentCharge}%',
                        maxLines: 1,
                        textOverflow: TextOverflow.ellipsis,
                        style: CustomStyle.darkHeading5TextStyle.copyWith(
                          color: _secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                color: _secondaryText,
                size: Dimensions.iconSizeLarge,
              ),
            ],
          ),
        ),
      );
    });
  }

  // Searchable bottom sheet listing every payment gateway.
  void _openMethodSheet(BuildContext context) {
    final RxString query = ''.obs;
    final TextEditingController searchController = TextEditingController();
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radius * 2.2),
          ),
        ),
        padding: EdgeInsets.only(
          top: Dimensions.heightSize * 0.8,
          left: Dimensions.paddingSize * 0.9,
          right: Dimensions.paddingSize * 0.9,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossStart,
            children: [
              Center(
                child: Container(
                  width: Dimensions.widthSize * 4,
                  height: Dimensions.heightSize * 0.5,
                  decoration: BoxDecoration(
                    color: _borderColor,
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                  ),
                ),
              ),
              verticalSpace(Dimensions.heightSize),
              TitleHeading4Widget(
                text: Strings.selectPaymentMethod,
                fontWeight: FontWeight.w700,
                color: _headingColor,
              ),
              verticalSpace(Dimensions.heightSize * 0.9),
              _searchField(searchController, query),
              verticalSpace(Dimensions.heightSize * 0.9),
              Flexible(
                child: Obx(() {
                  final String q = query.value.toLowerCase().trim();
                  final List filtered = controller.currencyList.where((c) {
                    if (q.isEmpty) return true;
                    final String name = (c.name ?? '').toString().toLowerCase();
                    final String code =
                        (c.currencyCode ?? '').toString().toLowerCase();
                    return name.contains(q) || code.contains(q);
                  }).toList();
                  if (filtered.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: Dimensions.heightSize * 2),
                      child: Center(
                        child: TitleHeading5Widget(
                          text: Strings.noDataFound,
                          color: _secondaryText,
                        ),
                      ),
                    );
                  }
                  final int selectedId = controller.selectedCurrencyId.value;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(bottom: Dimensions.heightSize),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _methodTile(filtered[index], selectedId, sheet: true),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _searchField(TextEditingController searchController, RxString query) {
    return TextField(
      controller: searchController,
      onChanged: (v) => query.value = v,
      style: CustomStyle.darkHeading4TextStyle.copyWith(
        color: _headingColor,
        fontWeight: FontWeight.w500,
      ),
      cursorColor: CustomColor.primaryLightColor,
      decoration: InputDecoration(
        isDense: true,
        hintText: Get.find<LanguageController>().getTranslation(Strings.search),
        hintStyle: CustomStyle.darkHeading4TextStyle.copyWith(
          color: _secondaryText,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: _secondaryText,
          size: Dimensions.iconSizeLarge,
        ),
        filled: true,
        fillColor: _fillColor,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Dimensions.widthSize,
          vertical: Dimensions.heightSize,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          borderSide: BorderSide(color: _borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          borderSide: BorderSide(
            width: 1.4,
            color: CustomColor.primaryLightColor,
          ),
        ),
      ),
    );
  }

  Widget _methodTile(dynamic currency, int selectedId, {bool sheet = false}) {
    final bool selected = selectedId == currency.id;
    final String name = (currency.name ?? '').toString();
    final String code = (currency.currencyCode ?? '').toString();
    final String subtitle =
        '$code  ·  ${currency.fixedCharge} + ${currency.percentCharge}%';
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.heightSize * 0.7),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        onTap: () {
          _onSelectMethod(currency);
          if (sheet && (Get.isBottomSheetOpen ?? false)) {
            Get.back();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSize * 0.55,
            vertical: Dimensions.paddingSize * 0.5,
          ),
          decoration: BoxDecoration(
            color: selected ? CustomColor.kDarkBlue : _cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
            border: Border.all(
              color: selected ? CustomColor.primaryLightColor : _borderColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              _gatewayLogo(currency),
              horizontalSpace(Dimensions.widthSize * 1.2),
              Expanded(
                child: Column(
                  crossAxisAlignment: crossStart,
                  children: [
                    CustomTitleHeadingWidget(
                      text: name,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                      style: CustomStyle.darkHeading4TextStyle.copyWith(
                        color: selected
                            ? CustomColor.primaryLightColor
                            : _headingColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    verticalSpace(Dimensions.heightSize * 0.15),
                    CustomTitleHeadingWidget(
                      text: subtitle,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                      style: CustomStyle.darkHeading5TextStyle.copyWith(
                        color: selected
                            ? CustomColor.primaryLightColor
                                .withValues(alpha: 0.7)
                            : _secondaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? CustomColor.primaryLightColor
                    : _secondaryText.withValues(alpha: 0.5),
                size: Dimensions.iconSizeLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Mirrors the exact assignments from the legacy method dropdown's onTap.
  void _onSelectMethod(dynamic value) {
    controller.remainingController.cardId.value = value.id;
    controller.remainingController.getRemainingBalanceProcess();
    controller.selectedCurrencyAlias.value = value.alias;
    controller.selectedCurrencyType.value = value.type;
    controller.selectedCurrencyId.value = value.id;
    controller.currencyWalletCode.value = value.currencyCode;
    controller.crypto.value = value.crypto;
    controller.rate.value = double.parse(value.rate);
    controller.fee.value = double.parse(value.fixedCharge);
    controller.limitMin.value =
        double.parse(value.minLimit) / controller.rate.value;
    controller.limitMax.value =
        double.parse(value.maxLimit) / controller.rate.value;
    controller.percentCharge.value = double.parse(value.percentCharge);
    controller.selectedCurrencyName.value = value.name;
  }

  Widget _gatewayLogo(dynamic currency) {
    final double size = Dimensions.iconSizeLarge * 2;
    final String base = Get.isRegistered<AppSettingsController>()
        ? Get.find<AppSettingsController>().baseUrl.value
        : '';
    final String path = controller.gatewayImagePath.value;
    final String img = (currency.image ?? '').toString();
    final String url = (base.isNotEmpty && path.isNotEmpty && img.isNotEmpty)
        ? '$base$path/$img'
        : '';
    if (url.isEmpty) {
      final String initial = (currency.name ?? '').toString().isNotEmpty
          ? (currency.name ?? '').toString()[0].toUpperCase()
          : '?';
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CustomColor.kDarkBlue,
          borderRadius: BorderRadius.circular(Dimensions.radius),
        ),
        child: CustomTitleHeadingWidget(
          text: initial,
          style: CustomStyle.darkHeading3TextStyle.copyWith(
            color: CustomColor.primaryLightColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return AppNetworkImage(
      url: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      radius: Dimensions.radius,
      backgroundColor: CustomColor.kDarkBlue,
    );
  }

  // ---- On-screen numeric keypad --------------------------------------------
  Widget _customNumKeyBoardWidget(BuildContext context) {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: Dimensions.widthSize * 0.6,
      mainAxisSpacing: Dimensions.heightSize * 0.2,
      childAspectRatio: 3 / 1.35,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      children: List.generate(
        controller.keyboardItemList.length,
        (index) => controller.inputItem(index),
      ),
    );
  }

  // ---- Primary CTA (always visible) ----------------------------------------
  Widget _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        bottom: Platform.isAndroid ? Dimensions.marginSizeVertical * 0.4 : 0.0,
      ),
      child: isLoading.value
          ? const CustomLoadingAPI()
          : PrimaryButton(
              title: buttonText,
              onPressed: onTap,
            ),
    );
  }
}
