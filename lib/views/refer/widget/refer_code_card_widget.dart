import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:share_plus/share_plus.dart';

import '../../../controller/app_settings/app_settings_controller.dart';

class ReferCodeCardWidget extends StatelessWidget {
  const ReferCodeCardWidget({super.key, required this.referCode});

  final String referCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.7),
      decoration: BoxDecoration(
        color: CustomColor.primaryLightColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
        border: Border.all(
          color: CustomColor.primaryLightColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          TitleHeading4Widget(
            text: Strings.referralCode,
            fontWeight: FontWeight.w500,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.8)
                : CustomColor.primaryLightColor.withValues(alpha: 0.6),
          ),
          verticalSpace(Dimensions.heightSize * 0.6),
          // Plain Text on purpose: the referral code is dynamic data and must
          // be rendered verbatim — label widgets pass their text through the
          // translation layer, which reformats unknown keys.
          Text(
            referCode,
            style: (Get.isDarkMode
                    ? CustomStyle.darkHeading1TextStyle
                    : CustomStyle.lightHeading1TextStyle)
                .copyWith(
              fontSize: Dimensions.headingTextSize1 * 1.1,
              color: Get.isDarkMode
                  ? CustomColor.primaryDarkTextColor
                  : CustomColor.primaryLightColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize),
          Row(
            mainAxisAlignment: mainCenter,
            children: [
              _actionButtonWidget(
                icon: Iconsax.copy,
                title: Strings.copy,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: referCode)).then((_) {
                    CustomSnackBar.success(Strings.addressCopyTo.translation);
                  });
                },
              ),
              horizontalSpace(Dimensions.widthSize),
              _actionButtonWidget(
                icon: Iconsax.share,
                title: Strings.share,
                onTap: () {
                  Share.share(_shareMessage());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // A real invitation instead of the bare code: pitch + code + store link
  // (link only when the admin has configured one). The pitch is a
  // translatable template with an {app} placeholder for the site name.
  String _shareMessage() {
    final String appName =
        Strings.appName.isNotEmpty ? Strings.appName : 'BANKGATE GLOBAL BILL PAY';
    final String link =
        Get.find<AppSettingsController>().appDownloadUrl.value;
    final buffer = StringBuffer(
      Strings.referralShareMessage.translation.replaceAll('{app}', appName),
    );
    buffer.write('\n\n${Strings.referralCode.translation}: $referCode');
    if (link.isNotEmpty) {
      buffer.write('\n\n$link');
    }
    return buffer.toString();
  }

  Expanded _actionButtonWidget({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        child: Container(
          padding:
              EdgeInsets.symmetric(vertical: Dimensions.paddingSize * 0.35),
          decoration: BoxDecoration(
            color: CustomColor.primaryLightColor,
            borderRadius: BorderRadius.circular(Dimensions.radius),
          ),
          child: Row(
            mainAxisAlignment: mainCenter,
            children: [
              Icon(
                icon,
                color: CustomColor.whiteColor,
                size: Dimensions.iconSizeDefault * 1.1,
              ),
              horizontalSpace(Dimensions.widthSize * 0.6),
              TitleHeading4Widget(
                text: title,
                fontWeight: FontWeight.w500,
                color: CustomColor.whiteColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
