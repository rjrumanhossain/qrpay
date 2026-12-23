import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../backend/model/transaction_log/transaction_log_model.dart';
import '../../../backend/utils/no_data_widget.dart';
import '../../../controller/drawer/transaction_controller.dart';
import '../../../language/strings.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../../widgets/bottom_navbar/transaction_history_widget.dart';
import '../../../widgets/expended_item_widget.dart';

class RemittanceLogScreen extends StatelessWidget {
  const RemittanceLogScreen({super.key, required this.controller});
  final TransactionController controller;

  @override
  Widget build(BuildContext context) {
    var data = controller.transactioData.data.transactions.remittance;
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: Dimensions.heightSize * 1.5,
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.78,
            child: RefreshIndicator(
              onRefresh: () => controller.getTransactionData(),
              child: data.isNotEmpty
                  ? ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSize * .3,
                      ),
                      separatorBuilder: (_, index) => verticalSpace(4),
                      itemCount: data.length,
                      itemBuilder: (_, i) {
                        return _mainListWidget(i, data, context);
                      },
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: NoDataWidget(
                            title: Strings.noTransaction.tr,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  GestureDetector _mainListWidget(int i, List<Remittance> data, BuildContext context) {
    RxBool isExpansion = false.obs;
    return GestureDetector(
      onTap: () {
        isExpansion.value = !isExpansion.value;
      },
      child: Column(
        children: [
          TransactionWidget(
            status: data[i].status,
            amount: data[i].requestAmount,
            payable: data[i].payable,
            title: data[i].transactionType,
            dateText: DateFormat.d().format(data[i].dateTime),
            transaction: data[i].trx,
            monthText: DateFormat.MMM().format(data[i].dateTime),
          ),
          Obx(() => Visibility(
                visible: isExpansion.value,
                child: Container(
                  padding: EdgeInsets.all(Dimensions.paddingSize * .6),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.04)
                        : CustomColor.primaryLightScaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
                    border: Border.all(
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor.withValues(alpha: 0.1)
                          : CustomColor.borderLightColor,
                    ),
                  ),
                  child: Column(
                    children: [
                      ExpendedItemWidget(
                        title: Strings.transactionId.tr,
                        value: data[i].trx,
                      ),
                      ExpendedItemWidget(
                        title: Strings.exchangeRate.tr,
                        value: data[i].exchangeRate,
                      ),
                      ExpendedItemWidget(
                        title: Strings.feesAndCharges.tr,
                        value: data[i].totalCharge,
                      ),
                      ExpendedItemWidget(
                        title: Strings.sendingCountry.tr,
                        value: data[i].sendingCountry,
                      ),
                      ExpendedItemWidget(
                        title: Strings.receivingCountry.tr,
                        value: data[i].receivingCountry,
                      ),
                      ExpendedItemWidget(
                        title: Strings.recipientName.tr,
                        value: data[i].receipientName,
                      ),
                      ExpendedItemWidget(
                        title: Strings.transactionType.tr,
                        value: data[i].transactionType,
                      ),
                      ExpendedItemWidget(
                        title: Strings.bankName.tr,
                        value: data[i].bankName,
                      ),
                      ExpendedItemWidget(
                        title: Strings.recipientGet.tr,
                        value: data[i].receipientGet,
                      ),
                      ExpendedItemWidget(
                        title: Strings.currentBalance.tr,
                        value: data[i].currentBalance,
                      ),
                      ExpendedItemWidget(
                        title: Strings.timeAndDate.tr,
                        value:
                            DateFormat('yyyy-MM-dd').format(data[i].dateTime),
                      ),
                    ],
                  ),
                ),
              ))
        ],
      ),
    );
  }
}
