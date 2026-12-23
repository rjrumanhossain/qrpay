import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../backend/model/transaction_log/transaction_log_model.dart';
import '../../backend/utils/custom_loading_api.dart';
import '../../backend/utils/no_data_widget.dart';
import '../../controller/drawer/transaction_controller.dart';
import '../../language/language_controller.dart';
import '../../language/strings.dart';
import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';
import '../../utils/responsive_layout.dart';
import '../../utils/size.dart';
import '../../widgets/appbar/appbar_widget.dart';
import '../../widgets/bottom_navbar/transaction_history_widget.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/expended_item_widget.dart';
import '../../widgets/inputs/primary_input_filed.dart';
import '../../widgets/shimmer/app_shimmer.dart';
import '../transaction_details/widget/transaction_details_sheet.dart';

/// One merged, date-sorted transaction feed with a type filter — replaces the
/// old 13-tab layout with a single professional list (Wise-style).
class TransactionLogScreen extends StatelessWidget {
  TransactionLogScreen({super.key});

  final controller = Get.put(TransactionController());

  /// 'all' + one key per transaction type (order = chip order).
  static const List<MapEntry<String, String>> _filters = [
    MapEntry('all', Strings.all),
    MapEntry('add_money', Strings.addMoneyLog),
    MapEntry('withdraw', Strings.withdrawLog),
    MapEntry('send_money', Strings.sendMoneyLog),
    MapEntry('bill_pay', Strings.billPayLog),
    MapEntry('top_up', Strings.mobileTopUpLog),
    MapEntry('virtual_card', Strings.virtualCardLog),
    MapEntry('remittance', Strings.remittanceLog),
    MapEntry('merchant_payment', Strings.merchantPaymentLog),
    MapEntry('make_payment', Strings.makePaymentLog),
    MapEntry('agent_money_out', Strings.agentMoneyOut),
    MapEntry('pay_link', Strings.payLink),
    MapEntry('pay_user_pay_link', Strings.payUserPayLink),
    MapEntry('add_sub_balance', Strings.addSubBalanceLog),
  ];

  final RxString selectedFilter = 'all'.obs;

  bool get _dark => Get.isDarkMode;

  Color get _borderColor => _dark
      ? CustomColor.whiteColor.withValues(alpha: 0.1)
      : CustomColor.borderLightColor;

  Color get _mutedColor => _dark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.6);

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.transactionLog),
        body: Obx(
          () => controller.isLoading
              ? const ShimmerLoadingList()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return Column(
      children: [
        verticalSpace(Dimensions.heightSize * 0.6),
        _filterChips(context),
        verticalSpace(Dimensions.heightSize * 0.4),
        Expanded(
          child: Obx(() {
            final entries = _filteredEntries(selectedFilter.value);
            return RefreshIndicator(
              onRefresh: () => controller.getTransactionData(),
              child: entries.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: NoDataWidget(
                            title: Strings.noTransaction.tr,
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSize * 0.8,
                      ),
                      itemCount: entries.length,
                      itemBuilder: (context, index) =>
                          _entryWidget(context, entries[index]),
                    ),
            );
          }),
        ),
      ],
    );
  }

  // ---- Filter chips ---------------------------------------------------------
  Widget _filterChips(BuildContext context) {
    final languageController = Get.put(LanguageController());
    return SizedBox(
      height: Dimensions.heightSize * 2.4,
      child: Obx(() {
        final String active = selectedFilter.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSize * 0.8,
          ),
          itemCount: _filters.length,
          separatorBuilder: (_, __) =>
              horizontalSpace(Dimensions.widthSize * 0.6),
          itemBuilder: (context, index) {
            final filter = _filters[index];
            final bool selected = filter.key == active;
            return InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () => selectedFilter.value = filter.key,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.widthSize * 1.4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: selected
                      ? CustomColor.primaryLightColor
                      : _dark
                          ? CustomColor.whiteColor.withValues(alpha: 0.05)
                          : CustomColor.whiteColor,
                  border: Border.all(
                    color: selected
                        ? CustomColor.primaryLightColor
                        : _borderColor,
                  ),
                ),
                child: Text(
                  languageController.getTranslation(filter.value),
                  style: CustomStyle.lightHeading4TextStyle.copyWith(
                    fontSize: Dimensions.headingTextSize5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? CustomColor.whiteColor : _mutedColor,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  // ---- Merged + filtered feed ------------------------------------------------
  List<_LogEntry> _filteredEntries(String filterKey) {
    final t = controller.transactioData.data.transactions;
    final List<_LogEntry> entries = [
      ...t.addMoney.map((e) => _LogEntry('add_money', e)),
      ...t.moneyOut.map((e) => _LogEntry('withdraw', e)),
      ...t.sendMoney.map((e) => _LogEntry('send_money', e)),
      ...t.billPay.map((e) => _LogEntry('bill_pay', e)),
      ...t.mobileTopUp.map((e) => _LogEntry('top_up', e)),
      ...t.virtualCard.map((e) => _LogEntry('virtual_card', e)),
      ...t.remittance.map((e) => _LogEntry('remittance', e)),
      ...t.merchantPayment.map((e) => _LogEntry('merchant_payment', e)),
      ...t.makePayment.map((e) => _LogEntry('make_payment', e)),
      ...t.agentMoneyOut.map((e) => _LogEntry('agent_money_out', e)),
      ...t.payLink.map((e) => _LogEntry('pay_link', e)),
      ...t.payUserPayLink.map((e) => _LogEntry('pay_user_pay_link', e)),
      ...t.addSubBalance.map((e) => _LogEntry('add_sub_balance', e)),
    ];
    final filtered = filterKey == 'all'
        ? entries
        : entries.where((e) => e.typeKey == filterKey).toList();
    filtered.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return filtered;
  }

  Widget _entryWidget(BuildContext context, _LogEntry entry) {
    final raw = entry.raw;
    // Add Money rows awaiting a crypto (Tatum) confirmation keep the inline
    // expansion with dynamic inputs; everything else opens the details sheet.
    if (raw is AddMoney && raw.status == 'Waiting' && raw.confirm == true) {
      return _tatumConfirmEntry(context, raw);
    }
    return TransactionWidget(
      status: raw.status,
      amount: raw.requestAmount,
      payable: entry.safe(() => raw.payable),
      title: raw.transactionType,
      dateText: DateFormat.d().format(raw.dateTime),
      monthText: DateFormat.MMM().format(raw.dateTime),
      transaction: raw.trx,
      onTap: () => TransactionDetailsSheet.show(
        trx: raw.trx,
        typeTitle: raw.transactionType,
        status: raw.status,
        dateTime: raw.dateTime,
        rows: [
          MapEntry(Strings.transactionId.translation, raw.trx),
          MapEntry(
              Strings.transactionType.translation, raw.transactionType),
          MapEntry(Strings.amount.translation, raw.requestAmount),
          if (entry.safe(() => raw.payable).isNotEmpty)
            MapEntry(Strings.payableAmount.translation, raw.payable),
          if (entry.safe(() => raw.totalCharge).isNotEmpty)
            MapEntry(Strings.feesAndCharges.translation, raw.totalCharge),
          if (entry.safe(() => raw.currentBalance).isNotEmpty)
            MapEntry(Strings.currentBalance.translation, raw.currentBalance),
          MapEntry(Strings.status.translation, raw.status),
          MapEntry(Strings.timeAndDate.translation,
              TransactionDetailsSheet.formatDate(raw.dateTime)),
        ],
      ),
    );
  }

  // ---- Legacy Tatum add-money confirm flow (unchanged behaviour) -------------
  Widget _tatumConfirmEntry(BuildContext context, AddMoney data) {
    RxBool isExpansion = false.obs;
    return Column(
      children: [
        TransactionWidget(
          status: data.status,
          amount: data.requestAmount,
          payable: data.payable,
          title: data.transactionType,
          dateText: DateFormat.d().format(data.dateTime),
          monthText: DateFormat.MMM().format(data.dateTime),
          transaction: data.trx,
          onTap: () {
            isExpansion.value = !isExpansion.value;
            if (isExpansion.value == true) {
              controller.inputFieldControllers.clear();
              controller.inputFields.clear();
              final metaData = data.dynamicInputs;
              for (int item = 0; item < metaData.length; item++) {
                var textEditingController = TextEditingController();
                controller.inputFieldControllers.add(textEditingController);
                controller.inputFields.add(
                  Column(
                    children: [
                      PrimaryInputWidget(
                        controller: controller.inputFieldControllers[item],
                        label: metaData[item].label,
                        hint: metaData[item].label,
                        isValidator: metaData[item].required,
                        isTrxHash: true,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            int.parse(
                                metaData[item].validation.max.toString()),
                          ),
                        ],
                      ),
                      verticalSpace(Dimensions.heightSize),
                    ],
                  ),
                );
              }
            } else {
              controller.inputFieldControllers.clear();
              controller.inputFields.clear();
            }
          },
        ),
        Obx(
          () => Visibility(
            visible: isExpansion.value,
            child: Container(
              margin: EdgeInsets.only(top: Dimensions.heightSize * 0.4),
              padding: EdgeInsets.all(Dimensions.paddingSize * .6),
              decoration: BoxDecoration(
                color: _dark
                    ? CustomColor.whiteColor.withValues(alpha: 0.04)
                    : CustomColor.primaryLightScaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
                border: Border.all(color: _borderColor),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  ExpendedItemWidget(
                    title: Strings.transactionId.tr,
                    value: data.trx,
                  ),
                  ExpendedItemWidget(
                    title: Strings.exchangeRate.tr,
                    value: data.exchangeRate,
                  ),
                  ExpendedItemWidget(
                    title: Strings.feesAndCharges.tr,
                    value: data.totalCharge,
                  ),
                  ExpendedItemWidget(
                    title: Strings.currentBalance.tr,
                    value: data.currentBalance,
                  ),
                  ExpendedItemWidget(
                    title: Strings.timeAndDate.tr,
                    value: DateFormat('yyyy-MM-dd').format(data.dateTime),
                  ),
                  Obx(
                    () => Column(
                      children: [
                        verticalSpace(Dimensions.heightSize * 0.5),
                        ...controller.inputFields.map((element) {
                          return element;
                        }),
                        controller.isTatumConfirmLoading
                            ? const CustomLoadingAPI()
                            : PrimaryButton(
                                title: Strings.proceed,
                                onPressed: () {
                                  controller.tatumConfirmProcess(
                                    context,
                                    data.confirmUrl,
                                  );
                                },
                              ),
                        verticalSpace(Dimensions.heightSize),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A single item in the merged feed: its filter key + the raw typed model.
class _LogEntry {
  _LogEntry(this.typeKey, this.raw);

  final String typeKey;
  final dynamic raw;

  DateTime get dateTime => raw.dateTime;

  /// Reads an optional field that not every log model defines
  /// (e.g. payable / currentBalance) without crashing.
  String safe(String Function() getter) {
    try {
      return getter();
    } catch (_) {
      return '';
    }
  }
}
