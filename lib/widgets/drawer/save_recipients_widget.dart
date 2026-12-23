import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qrpay/utils/custom_color.dart';
import 'package:qrpay/utils/custom_style.dart';
import 'package:qrpay/widgets/others/custom_glass/custom_glass_widget.dart';
import 'package:qrpay/widgets/text_labels/custom_title_heading_widget.dart';
import 'package:qrpay/widgets/text_labels/title_heading3_widget.dart';

import '../../utils/dimensions.dart';
import '../../utils/size.dart';
import '../text_labels/title_heading4_widget.dart';

class SaveRecipientWidget extends StatelessWidget {
  SaveRecipientWidget({
    super.key,
    required this.title,
    required this.subTitle,
    required this.type,
    required this.onTap,
  });

  final List<String> moreList = [
    "Edit Recipient",
    "Remove Recipient",
    // "Send"
  ];
  final String title, subTitle, type;
  final void Function(String?) onTap;

  @override
  Widget build(BuildContext context) {
    final String initial =
        title.trim().isNotEmpty ? title.trim()[0].toUpperCase() : '?';
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.marginSizeVertical * 0.3),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radius * 1.4),
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.05)
              : CustomColor.whiteColor,
          border: Border.all(
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.1)
                : CustomColor.borderLightColor,
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.5,
          vertical: Dimensions.paddingSize * 0.55,
        ),
        child: Row(
          children: [
            // Leading soft-green avatar with the recipient's initial.
            Container(
              height: Dimensions.heightSize * 4.2,
              width: Dimensions.heightSize * 4.2,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.08)
                    : CustomColor.kDarkBlue,
              ),
              child: TitleHeading3Widget(
                text: initial,
                fontWeight: FontWeight.w800,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor
                    : CustomColor.primaryLightColor,
              ),
            ),
            horizontalSpace(Dimensions.marginSizeHorizontal * .5),
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: crossStart,
                mainAxisAlignment: mainCenter,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: TitleHeading3Widget(
                          text: title,
                          fontWeight: FontWeight.w700,
                          color: Get.isDarkMode
                              ? CustomColor.primaryDarkTextColor
                              : CustomColor.primaryTextColor,
                          maxLines: 1,
                          textOverflow: TextOverflow.ellipsis,
                        ),
                      ),
                      horizontalSpace(Dimensions.paddingSize * .4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSize * .35,
                          vertical: Dimensions.paddingSize * .12,
                        ),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                Dimensions.radius * 0.8),
                            color: Get.isDarkMode
                                ? CustomColor.brightGreenColor
                                    .withValues(alpha: 0.16)
                                : CustomColor.kDarkBlue),
                        child: TitleHeading4Widget(
                          text: type,
                          fontSize: Dimensions.headingTextSize5,
                          fontWeight: FontWeight.w600,
                          color: Get.isDarkMode
                              ? CustomColor.brightGreenColor
                              : CustomColor.primaryLightColor,
                        ),
                      ),
                    ],
                  ),
                  verticalSpace(Dimensions.widthSize * 0.7),
                  CustomTitleHeadingWidget(
                    text: subTitle,
                    style: CustomStyle.darkHeading4TextStyle.copyWith(
                        fontSize: Dimensions.headingTextSize5,
                        fontWeight: FontWeight.w400,
                        color: Get.isDarkMode
                            ? CustomColor.primaryDarkTextColor
                                .withValues(alpha: 0.6)
                            : CustomColor.primaryLightTextColor
                                .withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: (() {
                _showDialog(context);
              }),
              child: Icon(
                Icons.more_vert,
                size: Dimensions.heightSize * 2,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.7)
                    : CustomColor.primaryLightTextColor.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(BuildContext context) {
    showDialog(
        barrierColor: CustomColor.whiteColor.withValues(alpha: 0.8),
        context: context,
        barrierDismissible: true,
        builder: (context) {
          return GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(
                    moreList.length,
                    (index) => Container(
                      alignment: Alignment.centerLeft,
                      width: MediaQuery.of(context).size.width * 0.6,
                      color: CustomColor.primaryLightColor.withValues(alpha: 0.1),
                      padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.widthSize * 1,
                          vertical: Dimensions.heightSize * 0.1),
                      child: TextButton(
                          onPressed: () {
                            onTap(moreList[index]);
                          },
                          child: Row(
                            children: [
                              Text(
                                moreList[index],
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: Dimensions.headingTextSize3,
                                  color: CustomColor.primaryLightColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          )),
                    ).customGlassWidget(
                        tintColor:
                            CustomColor.primaryLightColor.withValues(alpha: 0.2),
                        clipBorderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(
                              index == 2 ? Dimensions.radius * 1.2 : 0),
                          bottomRight: Radius.circular(
                              index == 2 ? Dimensions.radius * 1.2 : 0),
                          topLeft: Radius.circular(
                              index == 0 ? Dimensions.radius * 1.2 : 0),
                          topRight: Radius.circular(
                              index == 0 ? Dimensions.radius * 1.2 : 0),
                        )),
                  ),
                ),
              ));
        });
  }
}
