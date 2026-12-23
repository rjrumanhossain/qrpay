import 'package:iconsax/iconsax.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

class ReferStatsWidget extends StatelessWidget {
  const ReferStatsWidget({
    super.key,
    required this.totalRefers,
    required this.totalDeposit,
  });

  final String totalRefers;
  final String totalDeposit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _statCardWidget(
          icon: Iconsax.profile_2user,
          value: totalRefers,
          title: Strings.totalReferredUsers,
        ),
        horizontalSpace(Dimensions.widthSize),
        _statCardWidget(
          icon: Iconsax.wallet_3,
          value: totalDeposit,
          title: Strings.totalDeposit,
        ),
      ],
    );
  }

  Expanded _statCardWidget({
    required IconData icon,
    required String value,
    required String title,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.paddingSize * 0.6,
          horizontal: Dimensions.paddingSize * 0.4,
        ),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? CustomColor.primaryBGDarkColor
              : CustomColor.whiteColor,
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
          border: Border.all(
            color: CustomColor.primaryLightColor.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: CustomColor.primaryLightColor,
              size: Dimensions.iconSizeLarge,
            ),
            verticalSpace(Dimensions.heightSize * 0.5),
            TitleHeading3Widget(
              text: value,
              fontWeight: FontWeight.w600,
              maxLines: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
            verticalSpace(Dimensions.heightSize * 0.3),
            TitleHeading5Widget(
              text: title,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w500,
              maxLines: 2,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
                  : CustomColor.primaryLightColor.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
