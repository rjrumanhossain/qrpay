import 'package:qrpay/widgets/others/app_network_image.dart';

import '../../utils/basic_screen_imports.dart';
import '../text_labels/title_heading5_widget.dart';

/// Wise-style payment-link card: white surface, soft border, bold title,
/// price + currency, a semantic status pill and an overflow action menu
/// (edit / copy / toggle status). Actions & status logic are unchanged.
class PaymentLogWidget extends StatelessWidget {
  const PaymentLogWidget({
    super.key,
    required this.dateText,
    required this.status,
    required this.monthText,
    required this.title,
    required this.amount,
    required this.onEditTap,
    required this.onCopyTap,
    required this.onActiveTap,
    required this.onCloseTap,
    this.imageUrl = '',
  });

  final String monthText, dateText, status, title, amount;
  final String imageUrl;

  final VoidCallback onEditTap;
  final VoidCallback? onCopyTap;
  final VoidCallback? onActiveTap;
  final VoidCallback? onCloseTap;

  bool get _isActive => status.toLowerCase() == 'active';

  Color get _statusColor {
    final s = status.toLowerCase();
    if (s == 'active') return CustomColor.successColor;
    if (s.contains('pend')) return CustomColor.pendingColor;
    return CustomColor.redColor;
  }

  Color get _titleColor =>
      Get.isDarkMode ? CustomColor.whiteColor : CustomColor.primaryTextColor;

  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.paddingVerticalSize * 0.55),
      child: Container(
        padding: EdgeInsets.all(Dimensions.paddingSize * 0.6),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? CustomColor.primaryBGDarkColor
              : CustomColor.whiteColor,
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          border: Border.all(
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor,
          ),
        ),
        child: Row(
          crossAxisAlignment: crossStart,
          children: [
            _leadingTile(),
            horizontalSpace(Dimensions.widthSize * 1.1),
            Expanded(
              child: Column(
                crossAxisAlignment: crossStart,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: crossStart,
                    children: [
                      Expanded(
                        child: TitleHeading5Widget(
                          text: title,
                          maxLines: 1,
                          textOverflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w700,
                          fontSize: Dimensions.headingTextSize3,
                          color: _titleColor,
                        ),
                      ),
                      horizontalSpace(Dimensions.widthSize * 0.5),
                      _statusPill(),
                    ],
                  ),
                  verticalSpace(Dimensions.heightSize * 0.5),
                  TitleHeading5Widget(
                    text: amount,
                    maxLines: 1,
                    textOverflow: TextOverflow.ellipsis,
                    fontSize: Dimensions.headingTextSize4,
                    fontWeight: FontWeight.w700,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                  ),
                  verticalSpace(Dimensions.heightSize * 0.25),
                  TitleHeading5Widget(
                    text: '$dateText $monthText',
                    fontSize: Dimensions.headingTextSize6,
                    fontWeight: FontWeight.w500,
                    color: _mutedColor,
                  ),
                ],
              ),
            ),
            _actionMenu(),
          ],
        ),
      ),
    );
  }

  // Leading: link thumbnail when available, otherwise a forest-tinted
  // date tile so the row still leads with a strong visual anchor.
  Widget _leadingTile() {
    final double size = Dimensions.widthSize * 5.4;
    if (imageUrl.trim().isNotEmpty) {
      return AppNetworkImage(
        url: imageUrl,
        width: size,
        height: size,
        radius: Dimensions.radius * 1.1,
        backgroundColor: CustomColor.kDarkBlue,
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.whiteColor.withValues(alpha: 0.06)
            : CustomColor.kDarkBlue,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.1),
      ),
      child: Column(
        mainAxisAlignment: mainCenter,
        mainAxisSize: MainAxisSize.min,
        children: [
          TitleHeading5Widget(
            text: dateText,
            fontWeight: FontWeight.w800,
            fontSize: Dimensions.headingTextSize2,
            color: Get.isDarkMode
                ? CustomColor.brightGreenColor
                : CustomColor.primaryLightColor,
          ),
          TitleHeading5Widget(
            text: monthText,
            fontWeight: FontWeight.w600,
            fontSize: Dimensions.headingTextSize6,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.7)
                : CustomColor.primaryLightColor.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }

  Widget _statusPill() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.widthSize * 0.9,
        vertical: Dimensions.heightSize * 0.28,
      ),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Dimensions.radius * 2),
      ),
      child: TitleHeading5Widget(
        maxLines: 1,
        text: status,
        fontSize: Dimensions.headingTextSize6,
        fontWeight: FontWeight.w700,
        color: _statusColor,
      ),
    );
  }

  // Overflow menu: one proper PopupMenuItem per action (left-aligned icon +
  // label, consistent heights), constructive actions first and the
  // destructive Close last in red. Selecting an item closes the menu before
  // the action runs.
  Widget _actionMenu() {
    return PopupMenuButton<int>(
      elevation: 6,
      offset: Offset(0, Dimensions.heightSize * 2.2),
      color: Get.isDarkMode
          ? CustomColor.secondaryDarkColor
          : CustomColor.whiteColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
        side: BorderSide(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      ),
      padding: EdgeInsets.zero,
      icon: Icon(
        Icons.more_vert_rounded,
        size: Dimensions.heightSize * 1.8,
        color: _mutedColor,
      ),
      onSelected: (value) {
        switch (value) {
          case 0:
            onCopyTap?.call();
          case 1:
            onEditTap();
          case 2:
            _isActive ? onCloseTap?.call() : onActiveTap?.call();
        }
      },
      itemBuilder: (BuildContext context) => [
        if (_isActive) ...[
          _menuItem(
            value: 0,
            icon: Icons.link_rounded,
            label: Strings.copy.tr,
            color: _titleColor,
          ),
          _menuItem(
            value: 1,
            icon: Icons.edit_outlined,
            label: Strings.edit.tr,
            color: _titleColor,
          ),
          const PopupMenuDivider(),
          _menuItem(
            value: 2,
            icon: Icons.block_rounded,
            label: Strings.close.tr,
            color: CustomColor.redColor,
          ),
        ] else
          _menuItem(
            value: 2,
            icon: Icons.check_circle_outline_rounded,
            label: Strings.active.tr,
            color: CustomColor.successColor,
          ),
      ],
    );
  }

  PopupMenuItem<int> _menuItem({
    required int value,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return PopupMenuItem<int>(
      value: value,
      height: Dimensions.heightSize * 3.4,
      padding: EdgeInsets.symmetric(horizontal: Dimensions.widthSize * 1.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: Dimensions.iconSizeDefault * 0.92,
            color: color.withValues(alpha: 0.85),
          ),
          horizontalSpace(Dimensions.widthSize),
          TitleHeading5Widget(
            text: label,
            fontWeight: FontWeight.w600,
            fontSize: Dimensions.headingTextSize4,
            color: color,
          ),
        ],
      ),
    );
  }
}
