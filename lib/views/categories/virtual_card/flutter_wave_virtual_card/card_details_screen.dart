import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/shimmer/app_shimmer.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/buttons/primary_button.dart';

import '../../../../controller/categories/virtual_card/flutter_wave_virtual_card/virtual_card_controller.dart';
import '../../../../language/strings.dart';
import '../../../../utils/custom_color.dart';
import '../../../../utils/custom_style.dart';
import '../../../../utils/dimensions.dart';
import '../../../../utils/size.dart';
import '../../../../widgets/others/preview/details_row_widget.dart';
import '../../../../widgets/text_labels/custom_title_heading_widget.dart';

class CardDetailsScreen extends StatelessWidget {
  CardDetailsScreen({super.key});

  final controller = Get.put(VirtualCardController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.cardDetails),
        body: Obx(
          () => controller.isDetailsLoading
              ? const ShimmerLoadingList()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  Padding _bodyWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.9,
      ),
      child: Column(
        children: [
          _amountWidget(context),
          _cardDetailsWidget(context),
        ],
      ),
    );
  }

  // Wise-style muted secondary text (labels / hints).
  Color get _mutedColor => Get.isDarkMode
      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
      : CustomColor.primaryLightTextColor.withValues(alpha: 0.55);

  // Standard Wise card surface: white / dark + soft border, no heavy shadow.
  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.primaryBGDarkColor
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor,
        ),
      );

  Container _amountWidget(BuildContext context) {
    final data = controller.cardDetailsModel.data.myCards;
    final currency = controller.cardDetailsModel.data.baseCurr;
    final bool isActive = data.status == 1;
    final Color statusColor =
        isActive ? CustomColor.successColor : CustomColor.redColor;
    return Container(
      alignment: Alignment.center,
      height: MediaQuery.of(context).size.height * 0.2,
      decoration: _cardDecoration,
      margin:
          EdgeInsets.symmetric(vertical: Dimensions.marginSizeVertical * 0.2),
      child: Column(
        mainAxisAlignment: mainCenter,
        children: [
          CustomTitleHeadingWidget(
            text: '${data.amount} $currency',
            textAlign: TextAlign.center,
            style: CustomStyle.darkHeading1TextStyle.copyWith(
              fontSize: Dimensions.headingTextSize4 * 2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: Get.isDarkMode
                  ? CustomColor.brightGreenColor
                  : CustomColor.primaryLightColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.5),
          CustomTitleHeadingWidget(
            text: Strings.currentBalance,
            textAlign: TextAlign.center,
            style: CustomStyle.darkHeading4TextStyle.copyWith(
              fontWeight: FontWeight.w500,
              color: _mutedColor,
            ),
          ),
          verticalSpace(Dimensions.heightSize * 0.5),
          Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.6,
              vertical: Dimensions.heightSize * 0.35,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Dimensions.radius * 3),
            ),
            child: CustomTitleHeadingWidget(
              text: isActive ? Strings.active : Strings.deActivated,
              textAlign: TextAlign.center,
              style: CustomStyle.darkHeading4TextStyle.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
                fontSize: Dimensions.headingTextSize2 * 0.5,
              ),
            ),
          )
        ],
      ),
    );
  }

  Container _cardDetailsWidget(BuildContext context) {
    final data = controller.cardDetailsModel.data.myCards;
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      margin: EdgeInsets.only(top: Dimensions.heightSize * 0.4),
      decoration: _cardDecoration,
      child: Column(crossAxisAlignment: crossStart, children: [
        Padding(
          padding: EdgeInsets.only(
            top: Dimensions.marginSizeVertical * 0.7,
            bottom: Dimensions.marginSizeVertical * 0.3,
            left: Dimensions.paddingSize * 0.7,
            right: Dimensions.paddingSize * 0.7,
          ),
          child: CustomTitleHeadingWidget(
              text: Strings.cardDetails,
              textAlign: TextAlign.left,
              style: CustomStyle.f20w600pri.copyWith(
                fontWeight: FontWeight.w800,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor
                    : CustomColor.primaryTextColor,
              )),
        ),
        Divider(
          thickness: 1,
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.08)
              : CustomColor.borderLightColor.withValues(alpha: 0.7),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: Dimensions.marginSizeVertical * 0.3,
            bottom: Dimensions.marginSizeVertical * 0.6,
            left: Dimensions.paddingSize * 0.7,
            right: Dimensions.paddingSize * 0.7,
          ),
          child: Column(children: [
            DetailsRowWidget(
              variable: Strings.cardType,
              value: data.cardType,
            ),
            DetailsRowWidget(
              variable: Strings.accountId,
              value: data.accountId,
            ),
            DetailsRowWidget(
              variable: Strings.cardPan,
              value: data.cardPan,
            ),
            DetailsRowWidget(
              variable: Strings.cvc,
              value: data.cvv,
            ),
            DetailsRowWidget(
              variable: Strings.validity,
              value: data.expiration,
            ),
            DetailsRowWidget(
              variable: Strings.state,
              value: data.state,
            ),
            DetailsRowWidget(
              variable: Strings.zip,
              value: data.zipCode,
            ),
            DetailsRowWidget(
              variable: Strings.address,
              value: data.address,
            ),
            Padding(
              padding: EdgeInsets.only(
                bottom: Dimensions.marginSizeVertical * 0.4,
              ),
              child: Row(
                mainAxisAlignment: mainSpaceBet,
                children: [
                  CustomTitleHeadingWidget(
                    text: Strings.status,
                    style: CustomStyle.darkHeading4TextStyle.copyWith(
                      color: _mutedColor,
                    ),
                  ),
                  SizedBox(
                      width: MediaQuery.of(context).size.width * .35,
                      height: Dimensions.buttonHeight * 0.6,
                      child: Obx(
                        () => controller.isLoading
                            ? const CustomLoadingAPI()
                            : data.status == 1
                                ? PrimaryButton(
                                    title: Strings.block,
                                    onPressed: () {
                                      controller.cardBlockProcess(data.cardId);
                                    },
                                  )
                                : PrimaryButton(
                                    title: Strings.unblock,
                                    onPressed: () {
                                      controller
                                          .cardUnBlockProcess(data.cardId);
                                    }),
                      )),
                ],
              ),
            )
          ]),
        ),
      ]),
    );
  }
}
