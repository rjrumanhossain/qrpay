import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../text_labels/title_heading4_widget.dart';

extension PreviewRecipient on Widget {
  /// Wise-style recipient card: white surface w/ subtle border, bold header,
  /// bold name row + muted secondary row. Dark-mode aware.
  Widget previewRecipient({
    required recipient,
    required name,
    required subTitle,
    required nameRow,
    required subTitleRow,
  }) {
    final bool dark = Get.isDarkMode;
    final Color cardColor =
        dark ? CustomColor.whiteColor.withValues(alpha: 0.05) : CustomColor.whiteColor;
    final Color borderColor = dark
        ? CustomColor.whiteColor.withValues(alpha: 0.1)
        : CustomColor.borderLightColor;
    final Color headingColor =
        dark ? CustomColor.primaryDarkTextColor : CustomColor.primaryTextColor;
    final Color mutedColor = dark
        ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
        : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.marginSizeVertical * 0.6,
              bottom: Dimensions.marginSizeVertical * 0.4,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: TitleHeading4Widget(
              text: recipient,
              fontWeight: FontWeight.w700,
              color: headingColor,
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: borderColor.withValues(alpha: 0.6),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: Dimensions.marginSizeVertical * 0.4,
              bottom: Dimensions.marginSizeVertical * 0.6,
              left: Dimensions.paddingSize * 0.7,
              right: Dimensions.paddingSize * 0.7,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: mainSpaceBet,
                  children: [
                    TitleHeading4Widget(
                      text: name,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                    TitleHeading4Widget(
                      text: nameRow,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ],
                ),
                Visibility(
                  visible: subTitle == null ? false : true,
                  child: Padding(
                    padding: EdgeInsets.only(top: Dimensions.heightSize * 0.45),
                    child: Row(
                      mainAxisAlignment: mainSpaceBet,
                      children: [
                        TitleHeading4Widget(
                          text: subTitle ?? '',
                          fontWeight: FontWeight.w500,
                          color: mutedColor,
                        ),
                        TitleHeading4Widget(
                          text: subTitleRow ?? '',
                          fontWeight: FontWeight.w700,
                          color: headingColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
