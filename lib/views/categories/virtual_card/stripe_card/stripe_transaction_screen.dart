import 'package:intl/intl.dart';

import '../../../../controller/categories/virtual_card/stripe_card/stripe_transaction_controller.dart';
import '../../../../widgets/shimmer/app_shimmer.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../utils/responsive_layout.dart';
import '../../../../widgets/appbar/appbar_widget.dart';
import '../../../../widgets/bottom_navbar/transaction_history_widget.dart';

class StripeTransactionHistoryScreen extends StatelessWidget {
  StripeTransactionHistoryScreen({super.key});
  final controller = Get.put(StripeTransactionController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        backgroundColor: Get.isDarkMode
            ? CustomColor.primaryDarkScaffoldBackgroundColor
            : CustomColor.primaryLightScaffoldBackgroundColor,
        appBar: const AppBarWidget(text: Strings.transactionHistory),
        body: Obx(
          () => controller.isLoading
              ? const ShimmerLoadingList()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    var data = controller.stripeCardTransactionsModel.data.cardTransactions;

    return data.isNotEmpty
        ? RefreshIndicator(
            color: CustomColor.primaryLightColor,
            onRefresh: () async {
              controller.getCardTransactionHistory();
            },
            child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.marginSizeHorizontal * 0.9,
                  vertical: Dimensions.marginSizeVertical * 0.6,
                ),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  return TransactionWidget(
                    amount: data[index].amount,
                    title: '${'Trx'} ${data[index].trx}',
                    dateText: DateFormat.M().format(data[index].date),
                    transaction: data[index].status,
                    monthText: DateFormat.MMM().format(data[index].date),
                  );
                }),
          )
        : Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(Dimensions.paddingSize),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.08)
                        : CustomColor.kDarkBlue,
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: Dimensions.iconSizeLarge * 1.4,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                  ),
                ),
                verticalSpace(Dimensions.heightSize),
                TitleHeading4Widget(
                  text: Strings.noRecordFound,
                  fontWeight: FontWeight.w600,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                      : CustomColor.primaryLightTextColor
                          .withValues(alpha: 0.55),
                ),
              ],
            ),
          );
  }
}
