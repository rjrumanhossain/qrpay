import 'package:iconsax/iconsax.dart';
import 'package:qrpay/base/utils/utils.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';

class ReferredUserTileWidget extends StatelessWidget {
  const ReferredUserTileWidget({super.key, required this.user});

  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    final String name = (user['fullname'] ??
            user['name'] ??
            user['username'] ??
            user['email'] ??
            '')
        .toString();
    final String email = (user['email'] ?? '').toString();
    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.marginSizeVertical * 0.4),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.5,
        vertical: Dimensions.paddingSize * 0.4,
      ),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
        border: Border.all(
          color: CustomColor.primaryLightColor.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            alignment: Alignment.center,
            height: Dimensions.heightSize * 3,
            width: Dimensions.heightSize * 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CustomColor.primaryLightColor.withValues(alpha: 0.1),
            ),
            child: Icon(
              Iconsax.user,
              color: CustomColor.primaryLightColor,
              size: Dimensions.iconSizeLarge * 0.8,
            ),
          ),
          horizontalSpace(Dimensions.widthSize),
          Expanded(
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                TitleHeading4Widget(
                  text: name,
                  fontWeight: FontWeight.w500,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if (email.isNotEmpty && email != name) ...[
                  verticalSpace(Dimensions.heightSize * 0.2),
                  TitleHeading5Widget(
                    text: email,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                    color: Get.isDarkMode
                        ? CustomColor.primaryDarkTextColor
                            .withValues(alpha: 0.8)
                        : CustomColor.primaryLightColor.withValues(alpha: 0.6),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
