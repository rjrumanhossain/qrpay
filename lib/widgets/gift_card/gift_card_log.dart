import '../../backend/model/gift_card/my_gift_card_model.dart';
import '../../utils/basic_screen_imports.dart';
import '../others/app_network_image.dart';
import '../text_labels/title_heading5_widget.dart';

/// Wise-style purchase-history row: card thumbnail + name/trx on the left,
/// total payable + a semantic status pill on the right.
class GiftCardLog extends StatelessWidget {
  const GiftCardLog({super.key, required this.giftCard});

  final GiftCard giftCard;

  bool get _isDark => Get.isDarkMode;

  Color get _cardColor =>
      _isDark ? CustomColor.primaryBGDarkColor : CustomColor.whiteColor;

  Color get _borderColor => _isDark
      ? CustomColor.whiteColor.withValues(alpha: 0.08)
      : CustomColor.borderLightColor;

  Color get _headingColor =>
      _isDark ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  Color get _secondaryColor => _isDark
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  /// Maps the (loosely-typed) status field to a Wise semantic colour.
  Color get _statusColor {
    final value = giftCard.status.toString().toLowerCase();
    if (value.contains('success') ||
        value.contains('complete') ||
        value.contains('approved') ||
        value == '1') {
      return CustomColor.successColor;
    }
    if (value.contains('pending') || value.contains('progress')) {
      return CustomColor.pendingColor;
    }
    if (value.isEmpty || value == 'null') {
      return _secondaryColor;
    }
    return CustomColor.redColor;
  }

  String get _statusLabel {
    final value = giftCard.status.toString();
    if (value.isEmpty || value == 'null') return '-';
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.heightSize),
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.5),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        crossAxisAlignment: crossCenter,
        children: [
          AppNetworkImage(
            url: giftCard.cardImage,
            width: Dimensions.iconSizeLarge * 2.6,
            height: Dimensions.iconSizeLarge * 2.6,
            fit: BoxFit.cover,
            radius: Dimensions.radius,
            backgroundColor: _isDark
                ? CustomColor.whiteColor.withValues(alpha: 0.05)
                : CustomColor.primaryLightScaffoldBackgroundColor,
          ),
          horizontalSpace(Dimensions.widthSize * 1.2),
          Expanded(
            child: Column(
              crossAxisAlignment: crossStart,
              children: [
                TitleHeading2Widget(
                  text: giftCard.cardName,
                  fontSize: Dimensions.headingTextSize3,
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                  color: _headingColor,
                ),
                verticalSpace(Dimensions.heightSize * 0.3),
                Row(
                  children: [
                    TitleHeading5Widget(
                      text: Strings.trxId,
                      color: _secondaryColor,
                    ),
                    TitleHeading5Widget(
                      text: ': ${giftCard.trxId}',
                      color: _secondaryColor,
                      maxLines: 1,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
          horizontalSpace(Dimensions.widthSize * 0.8),
          Column(
            crossAxisAlignment: crossEnd,
            mainAxisSize: mainMin,
            children: [
              TitleHeading2Widget(
                text: '${giftCard.totalPayable} ${giftCard.walletCurrency}',
                fontSize: Dimensions.headingTextSize4,
                fontWeight: FontWeight.w800,
                color: _headingColor,
              ),
              verticalSpace(Dimensions.heightSize * 0.4),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.widthSize * 0.9,
                  vertical: Dimensions.heightSize * 0.25,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TitleHeading5Widget(
                  text: _statusLabel,
                  fontWeight: FontWeight.w700,
                  color: _statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
