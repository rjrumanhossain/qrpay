import 'package:iconsax/iconsax.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

import '../../../backend/model/refer/refer_data_model.dart';

class AccountLevelCardWidget extends StatelessWidget {
  const AccountLevelCardWidget({
    super.key,
    required this.level,
    required this.currencyCode,
  });

  final AccountLevel level;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: Dimensions.marginSizeVertical * 0.5),
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
      decoration: BoxDecoration(
        color: level.active
            ? CustomColor.primaryLightColor.withValues(alpha: 0.08)
            : Get.isDarkMode
                ? CustomColor.primaryBGDarkColor
                : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
        border: Border.all(
          color: level.active
              ? CustomColor.primaryLightColor
              : CustomColor.primaryLightColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Row(
            mainAxisAlignment: mainSpaceBet,
            children: [
              TitleHeading3Widget(
                text: level.title,
                fontWeight: FontWeight.w600,
              ),
              if (level.active)
                Icon(
                  Iconsax.tick_circle,
                  color: CustomColor.primaryLightColor,
                  size: Dimensions.iconSizeLarge * 0.9,
                ),
            ],
          ),
          verticalSpace(Dimensions.heightSize * 0.6),
          // The API's commission is a fixed amount per refer in the base
          // currency (the web shows "Commission Per Refer: 1.00 USD") —
          // NOT a percentage.
          _infoRowWidget(
            Strings.commissionPerRefer,
            '${level.commission.toStringAsFixed(2)} $currencyCode',
          ),
          verticalSpace(Dimensions.heightSize * 0.3),
          _infoRowWidget(Strings.requiredRefers, '${level.referUser}'),
          verticalSpace(Dimensions.heightSize * 0.3),
          _infoRowWidget(
            Strings.requiredDeposit,
            '${level.depositAmount} $currencyCode',
          ),
        ],
      ),
    );
  }

  Row _infoRowWidget(String title, String value) {
    return Row(
      mainAxisAlignment: mainSpaceBet,
      children: [
        TitleHeading5Widget(
          text: title,
          fontWeight: FontWeight.w500,
          color: Get.isDarkMode
              ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
              : CustomColor.primaryLightColor.withValues(alpha: 0.6),
        ),
        TitleHeading5Widget(
          text: value,
          fontWeight: FontWeight.w600,
          color: Get.isDarkMode
              ? CustomColor.primaryDarkTextColor
              : CustomColor.primaryLightTextColor,
        ),
      ],
    );
  }
}
