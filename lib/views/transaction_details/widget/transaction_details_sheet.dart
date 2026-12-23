import 'package:intl/intl.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

import '../controller/transaction_details_controller.dart';

/// Wise-style transaction details bottom sheet with PDF download / share.
class TransactionDetailsSheet {
  TransactionDetailsSheet._();

  /// Opens the sheet. [rows] is an ordered list of label(translated) → value.
  static void show({
    required String trx,
    required String typeTitle,
    String? status,
    DateTime? dateTime,
    required List<MapEntry<String, String>> rows,
  }) {
    final controller = Get.put(TransactionDetailsController());

    Color statusColor = status == 'Pending'
        ? CustomColor.pendingColor
        : (status?.toLowerCase() == 'success'
            ? CustomColor.successColor
            : CustomColor.redColor);

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(Get.context!).size.height * 0.85),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? CustomColor.primaryBGDarkColor
              : CustomColor.whiteColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize,
          vertical: Dimensions.paddingSize * 0.6,
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossStart,
            children: [
              // drag handle
              Center(
                child: Container(
                  width: Dimensions.widthSize * 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.2)
                        : CustomColor.borderLightColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              verticalSpace(Dimensions.heightSize * 1.4),
              Row(
                mainAxisAlignment: mainSpaceBet,
                children: [
                  Expanded(
                    child: TitleHeading2Widget(
                      text: Strings.transactionDetails,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (status != null && status.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.widthSize * 1.2,
                        vertical: Dimensions.heightSize * 0.35,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TitleHeading5Widget(
                        text: status,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                ],
              ),
              verticalSpace(Dimensions.heightSize * 0.4),
              TitleHeading4Widget(
                text: typeTitle,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
              ),
              verticalSpace(Dimensions.heightSize * 1.4),
              // detail card
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSize * 0.7,
                  vertical: Dimensions.paddingSize * 0.35,
                ),
                decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.04)
                      : CustomColor.primaryLightScaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
                  border: Border.all(
                    color: Get.isDarkMode
                        ? CustomColor.whiteColor.withValues(alpha: 0.1)
                        : CustomColor.borderLightColor,
                  ),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < rows.length; i++) ...[
                      _detailRow(rows[i].key, rows[i].value),
                      if (i != rows.length - 1)
                        Divider(
                          height: 1,
                          color: Get.isDarkMode
                              ? CustomColor.whiteColor.withValues(alpha: 0.08)
                              : CustomColor.borderLightColor
                                  .withValues(alpha: 0.7),
                        ),
                    ],
                  ],
                ),
              ),
              verticalSpace(Dimensions.heightSize * 1.6),
              // actions
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => controller.isDownloading.value
                          ? const CustomLoadingAPI()
                          : PrimaryButton(
                              title: Strings.downloadPdf,
                              buttonColor: Get.isDarkMode
                                  ? CustomColor.whiteColor
                                      .withValues(alpha: 0.08)
                                  : CustomColor.primaryLightColor,
                              onPressed: () => controller.downloadReceipt(
                                trx: trx,
                                title: typeTitle,
                                rows: rows,
                              ),
                            ),
                    ),
                  ),
                  horizontalSpace(Dimensions.widthSize),
                  Expanded(
                    child: Obx(
                      () => controller.isSharing.value
                          ? const CustomLoadingAPI()
                          : PrimaryButton(
                              title: Strings.shareReceipt,
                              onPressed: () => controller.shareReceipt(
                                trx: trx,
                                title: typeTitle,
                                rows: rows,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              verticalSpace(Dimensions.heightSize * 1.2),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _detailRow(String label, String value) {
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
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                  : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
            ),
          ),
          Expanded(
            flex: 6,
            child: TitleHeading4Widget(
              text: value,
              textAlign: TextAlign.right,
              fontWeight: FontWeight.w700,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Convenience formatter for the date row.
  static String formatDate(DateTime? dt) =>
      dt == null ? '' : DateFormat('dd MMM yyyy, hh:mm a').format(dt);
}
