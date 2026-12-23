import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:qrpay/utils/basic_screen_imports.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';
import 'package:qrpay/widgets/text_labels/title_heading5_widget.dart';
import 'package:share_plus/share_plus.dart';

import '../../../backend/utils/custom_loading_api.dart';
import '../../../backend/utils/custom_snackbar.dart';
import '../../../controller/categories/money_receiver_controller/money_receiver_controller.dart';
import '../../../custom_assets/assets.gen.dart';
import '../../../language/language_controller.dart';

class MoneyReceiveScreen extends StatelessWidget {
  MoneyReceiveScreen({super.key});

  final controller = Get.put(MoneyReceiverController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.moneyReceive),
        body: Obx(() => controller.isLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context)),
      ),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
          horizontal: Dimensions.marginSizeHorizontal * 0.9),
      physics: const BouncingScrollPhysics(),
      children: [
        verticalSpace(Dimensions.marginSizeVertical * 1.2),
        _headingWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 1.1),
        _qrCardWidget(context),
        verticalSpace(Dimensions.marginSizeVertical * 1.1),
        _buttonWidget(context),
        verticalSpace(Dimensions.marginSizeVertical),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  //                        Heading + grey subtitle
  // ---------------------------------------------------------------------------
  Column _headingWidget(BuildContext context) {
    return Column(
      children: [
        TitleHeading1Widget(
          text: Strings.moneyReceive,
          fontWeight: FontWeight.w800,
          textAlign: TextAlign.center,
          color: Get.isDarkMode
              ? CustomColor.primaryDarkTextColor
              : CustomColor.primaryTextColor,
        ),
        verticalSpace(Dimensions.heightSize * 0.6),
        TitleHeading5Widget(
          text:
              '${Get.find<LanguageController>().getTranslation(Strings.use)} ${Strings.appName} ${Get.find<LanguageController>().getTranslation(Strings.useAppForInstant)}',
          textAlign: TextAlign.center,
          color: Get.isDarkMode
              ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
              : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  //                     QR card: image + uniqueCode copy row
  // ---------------------------------------------------------------------------
  Container _qrCardWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.9),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? CustomColor.whiteColor.withValues(alpha: 0.04)
            : CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(Dimensions.radius * 1.8),
        border: Border.all(
          color: Get.isDarkMode
              ? CustomColor.whiteColor.withValues(alpha: 0.1)
              : CustomColor.borderLightColor,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // QR stays on a white tile so it scans in both themes.
          Container(
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.5),
            decoration: BoxDecoration(
              color: CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
            ),
            child: SizedBox(
              width: Dimensions.widthSize * 22,
              height: Dimensions.heightSize * 20,
              child: controller.receiveMoneyModel.data.qrCode != ''
                  ? AppNetworkImage(
                      url: controller.receiveMoneyModel.data.qrCode,
                      fit: BoxFit.contain,
                      radius: 0,
                    )
                  : const Text(''),
            ),
          ),
          verticalSpace(Dimensions.heightSize * 1.2),
          Divider(
            height: 1,
            color: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.borderLightColor.withValues(alpha: 0.7),
          ),
          verticalSpace(Dimensions.heightSize * 1.2),
          _copyRowWidget(context),
        ],
      ),
    );
  }

  Row _copyRowWidget(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: crossStart,
            children: [
              TitleHeading5Widget(
                text: Strings.qrAddress,
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor.withValues(alpha: 0.55),
              ),
              verticalSpace(Dimensions.heightSize * 0.3),
              Text(
                controller.inputController.text,
                style: (Get.isDarkMode
                        ? CustomStyle.darkHeading3TextStyle
                        : CustomStyle.lightHeading3TextStyle)
                    .copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor
                      : CustomColor.primaryTextColor,
                ),
              ),
            ],
          ),
        ),
        horizontalSpace(Dimensions.widthSize),
        GestureDetector(
          onTap: () => _copyQrAddress(context),
          child: CircleAvatar(
            radius: Dimensions.radius * 2,
            backgroundColor: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.kDarkBlue,
            child: SvgPicture.asset(
              Assets.icon.copy,
              width: Dimensions.widthSize * 1.8,
              colorFilter: ColorFilter.mode(
                Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor
                    : CustomColor.primaryLightColor,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  //                         Copy + Share pill buttons
  // ---------------------------------------------------------------------------
  Row _buttonWidget(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            title: Strings.copy,
            buttonColor: Get.isDarkMode
                ? CustomColor.whiteColor.withValues(alpha: 0.08)
                : CustomColor.primaryLightColor,
            onPressed: () => _copyQrAddress(context),
          ),
        ),
        horizontalSpace(Dimensions.widthSize),
        Expanded(
          child: PrimaryButton(
            title: Strings.share,
            onPressed: () {
              Share.share(controller.receiveMoneyModel.data.qrCode);
            },
          ),
        ),
      ],
    );
  }

  void _copyQrAddress(BuildContext context) {
    Clipboard.setData(
      ClipboardData(text: controller.inputController.text),
    ).then((_) {
      CustomSnackBar.success(Strings.linkCopiedSuccessfully.translation);
    });
  }
}
