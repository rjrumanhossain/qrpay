import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/utils/dimensions.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/utils/size.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';
import 'package:qrpay/widgets/others/limit_widget.dart';

import '../../../backend/model/remittance/remittance_get_recipient_model.dart';
import '../../../backend/model/remittance/remittance_info_model.dart';
import '../../../controller/app_settings/app_settings_controller.dart';
import '../../../controller/categories/remittance/remitance_controller.dart';
import '../../../language/strings.dart';
import '../../../routes/routes.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/custom_style.dart';
import '../../../widgets/dropdown/custom_dropdown_menu.dart';
import '../../../widgets/inputs/input_with_text.dart';
import '../../../widgets/others/app_network_image.dart';
import '../../../widgets/others/limit_information_widget.dart';
import '../../../widgets/text_labels/custom_title_heading_widget.dart';
import '../../../widgets/text_labels/title_heading5_widget.dart';

class RemittanceScreen extends StatelessWidget {
  RemittanceScreen({super.key});

  final controller = Get.put(RemittanceController());
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.remittance),
        body: Obx(
          () => controller.isLoading
              ? const CustomLoadingAPI()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Defensive readers over already-parsed API data (never throw in build)
  // ------------------------------------------------------------------

  String get _flagBaseUrl {
    try {
      return Get.find<AppSettingsController>().baseUrl.value;
    } catch (_) {
      return '';
    }
  }

  String get _fromFlagDir {
    try {
      return controller.remittanceInfoModel.data.fromCountryFlugPath;
    } catch (_) {
      return '';
    }
  }

  String get _toFlagDir {
    try {
      return controller.remittanceInfoModel.data.toCountryFlugPath;
    } catch (_) {
      return '';
    }
  }

  double? get _walletBalance {
    try {
      return controller.remittanceInfoModel.data.userWallet.balance;
    } catch (_) {
      return null;
    }
  }

  /// Small circular flag shown inside the country dropdowns (Wise-style).
  /// Returns null (no leading widget) whenever the flag can't be resolved,
  /// so the dropdown falls back to its plain label rendering.
  Widget? _countryFlag(
      List<Country> list, String selectedName, String flagDir) {
    if (_flagBaseUrl.isEmpty || flagDir.isEmpty || list.isEmpty) return null;
    final country =
        list.firstWhereOrNull((e) => e.country == selectedName) ?? list.first;
    final flag = country.flag?.toString() ?? '';
    if (flag.isEmpty) return null;
    final double size = Dimensions.iconSizeLarge * 0.92;
    return Padding(
      padding: EdgeInsets.only(left: Dimensions.widthSize * 0.7),
      child: AppNetworkImage(
        url: "$_flagBaseUrl$flagDir/$flag",
        width: size,
        height: size,
        shape: BoxShape.circle,
      ),
    );
  }

  Form _bodyWidget(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.marginSizeHorizontal * 0.9,
        ),
        children: [
          _countryInput(context),
          _dropdownInput(context),
          _selectedInputWidget(context),
          _buttonWidget(context),
        ],
      ),
    );
  }

  Container _countryInput(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          CustomTitleHeadingWidget(
            text: Strings.sendingCountry,
            style: CustomStyle.darkHeading4TextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.8),
          CustomDropdownMenu<Country>(
            selectMethod: controller.selectedSendingCountry,
            itemsList: controller.sendingCountryList,
            leading: _countryFlag(
              controller.sendingCountryList,
              controller.selectedSendingCountry.value,
              _fromFlagDir,
            ),
            onChanged: (value) {
              controller.selectedSendingCountry.value = value!.country;
              controller.sendingCountryId.value = value.id;
              controller.selectedSendingCountryCode.value = value.code;
              controller.fromCountriesRate.value = value.rate;
              controller.recipientGet;
            },
          ),
          verticalSpace(Dimensions.heightSize * 0.5),
          CustomTitleHeadingWidget(
            text: Strings.receivingCountry,
            style: CustomStyle.darkHeading4TextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.8),
          CustomDropdownMenu<Country>(
            selectMethod: controller.selectedReceivingCountry,
            itemsList: controller.receivingCountryList,
            leading: _countryFlag(
              controller.receivingCountryList,
              controller.selectedReceivingCountry.value,
              _toFlagDir,
            ),
            onChanged: (value) {
              controller.selectedReceivingCountry.value = value!.country;
              controller.receivingCountryId.value = value.id;
              controller.selectedReceivingCountryCode.value = value.code;
              controller.toCountriesRate.value = value.rate;
              controller.recipientGet;
              controller.remittanceGetRecipientProcess();
            },
          ),
        ],
      ),
    );
  }

  Column _dropdownInput(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        verticalSpace(Dimensions.heightSize * 0.5),
        //!receiving method
        CustomTitleHeadingWidget(
          text: Strings.receivingMethod,
          style: CustomStyle.labelTextStyle.copyWith(
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor
                : CustomColor.primaryTextColor,
          ),
        ),
        verticalSpace(Dimensions.heightSize * 0.5),
        _methodChips(context),
        verticalSpace(Dimensions.heightSize * 0.8),

        CustomTitleHeadingWidget(
            text: Strings.recipient,
            style: CustomStyle.labelTextStyle.copyWith(
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            )),
        verticalSpace(Dimensions.heightSize * 0.5),
        Row(
          children: [
            Expanded(
              flex: 9,
              child: CustomDropdownMenu<RecipientInfo>(
                onChanged: (value) {
                  controller.selectedRecipient.value =
                      "${value!.firstname} ${value.lastname}";
                  controller.selectedRecipientId.value = value.id;
                },
                itemsList: controller.recipientList,
                selectMethod: controller.selectedRecipient,
              ),
            ),
            horizontalSpace(Dimensions.widthSize * 0.5),
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: (() {
                  Get.toNamed(Routes.addRecipientScreen);
                }),
                child: Container(
                  height: Dimensions.heightSize * 3.2,
                  width: Dimensions.widthSize * 8.2,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(Dimensions.radius * 1.2),
                    color: CustomColor.primaryLightColor,
                  ),
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: Dimensions.marginSizeHorizontal * 0.4,
                    ),
                    child: FittedBox(
                      child: CustomTitleHeadingWidget(
                        text: Strings.addPlus,
                        style: CustomStyle.lightHeading4TextStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: Dimensions.headingTextSize3,
                          color: CustomColor.whiteColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        verticalSpace(Dimensions.heightSize * 0.9),
      ],
    );
  }

  /// Wise-style segmented pill chips for the delivery method
  /// (bank transfer / wallet / cash pickup). Same selection side effects as
  /// the previous dropdown: set label + trx type, then re-fetch recipients.
  Widget _methodChips(BuildContext context) {
    return Wrap(
      spacing: Dimensions.widthSize * 0.8,
      runSpacing: Dimensions.heightSize * 0.6,
      children: controller.transactionTypeList.map((type) {
        final bool isSelected =
            controller.selectedMethod.value == type.labelName;
        final Color selectedText = Get.isDarkMode
            ? CustomColor.brightGreenColor
            : CustomColor.primaryLightColor;
        return GestureDetector(
          onTap: () {
            controller.selectedMethod.value = type.labelName;
            controller.selectedTrxType.value = type.fieldName;
            controller.remittanceGetRecipientProcess();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.widthSize * 1.6,
              vertical: Dimensions.heightSize * 0.75,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? (Get.isDarkMode
                      ? CustomColor.brightGreenColor.withValues(alpha: 0.15)
                      : CustomColor.kDarkBlue)
                  : (Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.05)
                      : CustomColor.whiteColor),
              borderRadius: BorderRadius.circular(Dimensions.radius * 5),
              border: Border.all(
                width: isSelected ? 1.4 : 1,
                color: isSelected
                    ? selectedText
                    : (Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.12)
                        : CustomColor.borderLightColor),
              ),
            ),
            child: Text(
              type.labelName,
              style: CustomStyle.lightHeading4TextStyle.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? selectedText
                    : (Get.isDarkMode
                        ? CustomColor.primaryDarkTextColor
                        : CustomColor.primaryTextColor),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Column _selectedInputWidget(BuildContext context) {
    var currency = controller.baseCurrency.value;
    final double? balance = _walletBalance;
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        InputWithText(
          hint: Strings.zero00,
          suffixText: controller.selectedSendingCountryCode.value.toString(),
          controller: controller.amountController,
          label: Strings.amount,
          onChanged: (amount) {
            if (controller.amountController.text.isEmpty) {
              controller.amountController.text = "";
            } else {
              controller.remainingController.senderAmount.value =
                  controller.amountController.text;
              controller.remainingController.getRemainingBalanceProcess();
            }
            controller.recipientGet;
            controller.getFee(rate: controller.fromCountriesRate.value);
          },
        ),
        // "Available: X USD" hint from the already-fetched user wallet.
        if (balance != null) ...[
          verticalSpace(Dimensions.heightSize * 0.3),
          Row(
            children: [
              TitleHeading5Widget(
                text: Strings.balance,
                textAlign: TextAlign.left,
                fontWeight: FontWeight.w500,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
                    : CustomColor.primaryLightColor.withValues(alpha: 0.6),
              ),
              TitleHeading5Widget(
                text: ": ${balance.toStringAsFixed(2)} $currency",
                textAlign: TextAlign.left,
                fontWeight: FontWeight.w500,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
                    : CustomColor.primaryLightColor.withValues(alpha: 0.6),
              ),
            ],
          ),
        ],
        verticalSpace(Dimensions.heightSize * 0.3),
        LimitWidget(
            fee: "${controller.totalFee.value.toStringAsFixed(4)} $currency",
            limit:
                "${controller.minLimit.value.toString()} $currency - ${controller.maxLimit.value.toString()} $currency "),
        LimitInformationWidget(
          showDailyLimit: controller.dailyLimit.value == 0.0 ? false : true,
          showMonthlyLimit: controller.monthlyLimit.value == 0.0 ? false : true,
          transactionLimit:
              '${controller.minLimit.value} - ${controller.maxLimit.value} ${controller.baseCurrency.value}',
          dailyLimit:
              '${controller.dailyLimit.value} ${controller.baseCurrency.value}',
          monthlyLimit:
              '${controller.monthlyLimit.value} ${controller.baseCurrency.value}',
          remainingMonthLimit:
              '${controller.remainingController.remainingMonthLyLimit.value} ${controller.baseCurrency.value}',
          remainingDailyLimit:
              '${controller.remainingController.remainingDailyLimit.value} ${controller.baseCurrency.value}',
        ),
        // Wise signature: live exchange-rate pill between the two amounts.
        _exchangeRateChip(),
        InputWithText(
          hint: Strings.zero00,
          suffixText: controller.selectedReceivingCountryCode.value.toString(),
          controller: controller.recipientGetController,
          label: Strings.recipientGet,
          onChanged: (amount) {
            controller.senderSendAmount;
          },
        ),
      ],
    );
  }

  /// "1 USD = 1.5000 AUD" pill computed from the selected countries' rates
  /// (to_rate / from_rate — the same rates the conversion inputs use).
  Widget _exchangeRateChip() {
    final double fromRate = controller.fromCountriesRate.value;
    final double toRate = controller.toCountriesRate.value;
    final double rate = fromRate > 0 ? toRate / fromRate : toRate;
    final Color accent = Get.isDarkMode
        ? CustomColor.brightGreenColor
        : CustomColor.primaryLightColor;
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.6),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.widthSize * 1.4,
          vertical: Dimensions.heightSize * 0.55,
        ),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? CustomColor.brightGreenColor.withValues(alpha: 0.12)
              : CustomColor.kDarkBlue,
          borderRadius: BorderRadius.circular(Dimensions.radius * 5),
        ),
        child: Row(
          mainAxisSize: mainMin,
          children: [
            Icon(
              Icons.trending_up,
              size: Dimensions.iconSizeDefault * 1.1,
              color: accent,
            ),
            horizontalSpace(Dimensions.widthSize * 0.6),
            Text(
              "1 ${controller.selectedSendingCountryCode.value} = ${rate.toStringAsFixed(4)} ${controller.selectedReceivingCountryCode.value}",
              style: CustomStyle.lightHeading4TextStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    final double senderAmount = double.tryParse(
            controller.remainingController.senderAmount.value) ??
        0.0;
    final bool canSend = senderAmount > 0 &&
        senderAmount <= controller.dailyLimit.value &&
        senderAmount <= controller.monthlyLimit.value;
    return Container(
      margin: EdgeInsets.symmetric(vertical: Dimensions.marginSizeVertical),
      child: PrimaryButton(
        disable: !canSend,
        title: Strings.send,
        onPressed: () {
          if (canSend) {
            // PIN is asked on the preview screen's final Confirm.
            controller.togoRemittancePreview();
          }
        },
      ),
    );
  }
}
