part of '../cardyfie_transaction_screen.dart';

class CardyfieExpandableWidget extends StatefulWidget {
  const CardyfieExpandableWidget({
    super.key,
    required this.amount,
    required this.title,
    required this.dateText,
    required this.transaction,
    required this.monthText,
    required this.status,
    required this.amountType,
  });

  final String title,
      monthText,
      dateText,
      amount,
      transaction,
      status,
      amountType;

  @override
  State<CardyfieExpandableWidget> createState() =>
      _CardyfieExpandableWidgetState();
}

class _CardyfieExpandableWidgetState extends State<CardyfieExpandableWidget> {
  bool isExpanded = false;

  Color get _statusColor {
    switch (widget.status.toLowerCase()) {
      case 'success':
      case 'approved':
      case 'completed':
        return CustomColor.successColor;
      case 'pending':
      case 'processing':
        return CustomColor.pendingColor;
      default:
        return CustomColor.redColor;
    }
  }

  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  Color get _valueColor =>
      Get.isDarkMode ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;

  @override
  Widget build(BuildContext context) {
    final bool isCredit = widget.amountType.toLowerCase().contains('credit') ||
        widget.amountType.toLowerCase().contains('receive');
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.paddingSize * 0.5),
      child: GestureDetector(
        onTap: () {
          setState(() {
            isExpanded = !isExpanded;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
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
          padding: EdgeInsets.all(Dimensions.paddingSize * 0.7),
          child: Column(
            children: [
              // Top Row (icon, title + status, amount + date)
              Row(
                crossAxisAlignment: crossCenter,
                children: [
                  Container(
                    padding: EdgeInsets.all(Dimensions.paddingSize * 0.35),
                    decoration: BoxDecoration(
                      color: Get.isDarkMode
                          ? CustomColor.whiteColor.withValues(alpha: 0.08)
                          : CustomColor.kDarkBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                      size: Dimensions.heightSize * 1.7,
                      color: Get.isDarkMode
                          ? CustomColor.brightGreenColor
                          : CustomColor.primaryLightColor,
                    ),
                  ),
                  horizontalSpace(Dimensions.marginSizeHorizontal * 0.6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: crossStart,
                      children: [
                        TitleHeading3Widget(
                          text: widget.title,
                          fontWeight: FontWeight.w700,
                          color: _valueColor,
                        ),
                        verticalSpace(Dimensions.heightSize * 0.2),
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: Dimensions.heightSize * 0.8,
                              color: _statusColor,
                            ),
                            horizontalSpace(4),
                            Text(
                              widget.status,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: Dimensions.headingTextSize5,
                                color: _statusColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TitleHeading4Widget(
                        text: widget.amount,
                        color: _valueColor,
                        fontWeight: FontWeight.w700,
                      ),
                      verticalSpace(Dimensions.heightSize * 0.2),
                      TitleHeading5Widget(
                        text: widget.dateText,
                        color: _mutedColor,
                      ),
                    ],
                  ),
                ],
              ),

              // Expanded section
              if (isExpanded) ...[
                verticalSpace(Dimensions.marginSizeVertical * 0.6),
                Divider(
                  height: 1,
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.08)
                      : CustomColor.borderLightColor.withValues(alpha: 0.7),
                ),
                verticalSpace(Dimensions.marginSizeVertical * 0.6),

                _rowItem(Strings.trxID, widget.transaction),
                verticalSpace(8),
                _rowItem(Strings.amountType, widget.amountType),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowItem(String title, String value) {
    return Row(
      crossAxisAlignment: crossStart,
      children: [
        Expanded(
          flex: 4,
          child: TitleHeading5Widget(text: title, color: _mutedColor),
        ),
        horizontalSpace(Dimensions.widthSize),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
