import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../controller/categories/virtual_card/strowallet_card/strowallelt_info_controller.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/appbar/appbar_widget.dart';
import '../../../../widgets/inputs/input_with_text.dart';
import '../../../../widgets/text_labels/title_heading5_widget.dart';
import '../../../set_up_pin/controller/set_up_pin_controller.dart';
import 'card_holder_form_widget.dart';
import 'empty_virtual_card_widget.dart';

class CrateStrowalletScreen extends StatelessWidget {
  CrateStrowalletScreen({super.key});
  final controller = Get.put(VirtualStrowalletCardController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBarWidget(text: controller.appBarTitle.value),
        body: controller.isLoading ||
                controller.isBuyCardLoading ||
                controller.isCreateCardInfoLoading
            ? const CustomLoadingAPI()
            // The card model carries everything this screen needs (holder
            // flag, wallet, charges) — retry until it loads.
            : controller.hasCardData.value
                ? _bodyWidget(context)
                : _retryScrollable(context),
      ),
    );
  }

  // Scrollable wrapper so the retry state supports pull-to-refresh.
  Widget _retryScrollable(BuildContext context) {
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          verticalSpace(Dimensions.heightSize * 8),
          _retryWidget(context),
        ],
      ),
    );
  }

  // Card data failed to load — friendly Wise-style retry state.
  Widget _retryWidget(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 1.2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: Dimensions.iconSizeLarge * 2.6,
              height: Dimensions.iconSizeLarge * 2.6,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Get.isDarkMode
                    ? CustomColor.whiteColor.withValues(alpha: 0.06)
                    : CustomColor.kDarkBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.credit_card_outlined,
                color: Get.isDarkMode
                    ? CustomColor.brightGreenColor
                    : CustomColor.primaryLightColor,
                size: Dimensions.iconSizeLarge * 1.2,
              ),
            ),
            verticalSpace(Dimensions.heightSize * 0.9),
            CustomTitleHeadingWidget(
              text: Strings.somethingWentWrong,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: (Get.isDarkMode
                      ? CustomStyle.darkHeading5TextStyle
                      : CustomStyle.lightHeading5TextStyle)
                  .copyWith(
                color: Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor
                        .withValues(alpha: 0.55),
              ),
            ),
            verticalSpace(Dimensions.heightSize * 1.2),
            PrimaryButton(
              title: Strings.restart,
              onPressed: () {
                controller.getStrowalletCardData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    // Pull-to-refresh re-fetches the card data (which re-syncs the holder).
    return RefreshIndicator(
      color: CustomColor.primaryLightColor,
      backgroundColor: Get.isDarkMode
          ? CustomColor.primaryBGDarkColor
          : CustomColor.whiteColor,
      onRefresh: () async {
        await controller.getStrowalletCardData();
      },
      child: Obx(
        () => ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding:
              EdgeInsets.symmetric(horizontal: Dimensions.paddingSize * 0.7),
          children: [
            if (!controller.holderExists.value) ...[
              _cardHolderForm(context),
            ] else ...[
              _imageWidget(context),
              _cardHolderTile(context),
              _amountFields(context),
              _limitBalance(context),
              _chargeWidget(context),
              _buttonWidget(context),
            ]
          ],
        ),
      ),
    );
  }

  Widget _imageWidget(BuildContext context) {
    final info = controller.strowalletCardModel.data.cardBasicInfo;
    return EmptyVirtualCardWidget(
      cardBgNetwork: info.cardBg,
      siteLogo: info.siteLogo,
    );
  }

  Container _amountFields(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.paddingSize),
      child: InputWithText(
        controller: controller.fundAmountController,
        hint: Strings.zero00,
        label: Strings.cardAmount,
        suffixText:
            controller.strowalletCardModel.data.userWallet.first.currency.code,
        onChanged: (value) {
          controller.getStrowalletCardInfo();
        },
      ),
    );
  }

  // Wise-style bordered card decoration used across the chrome of this screen.
  BoxDecoration get _wiseCardDecoration => BoxDecoration(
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

  Widget _infoRow(String label, String value, {bool emphasized = false}) {
    final emphasizedColor = Get.isDarkMode
        ? CustomColor.brightGreenColor
        : CustomColor.primaryLightColor;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.heightSize * 0.5),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        children: [
          TitleHeading4Widget(
            text: label,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized
                ? emphasizedColor
                : (Get.isDarkMode
                    ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.6)
                    : CustomColor.primaryLightTextColor
                        .withValues(alpha: 0.55)),
          ),
          Flexible(
            child: TitleHeading4Widget(
              text: value,
              textAlign: TextAlign.right,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
              color: emphasized
                  ? emphasizedColor
                  : (Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor
                      : CustomColor.primaryTextColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoDivider() {
    return Divider(
      height: Dimensions.heightSize,
      color: Get.isDarkMode
          ? CustomColor.whiteColor.withValues(alpha: 0.08)
          : CustomColor.borderLightColor.withValues(alpha: 0.7),
    );
  }

  Container _limitBalance(BuildContext context) {
    var userData = controller.strowalletCardModel.data.userWallet;
    var limitData = controller.strowalletCardModel.data.cardCharge;
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.marginSizeVertical * 0.6,
        bottom: Dimensions.marginSizeVertical * 0.6,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.3,
      ),
      decoration: _wiseCardDecoration,
      child: Column(
        children: [
          _infoRow(
            Strings.limit,
            "${limitData.minLimit} ${userData.first.currency.code} - ${limitData.maxLimit} ${userData.first.currency.code}",
          ),
          _infoDivider(),
          _infoRow(
            Strings.balance,
            "${userData.first.balance.toStringAsFixed(2)} ${userData.first.currency.code}",
          ),
        ],
      ),
    );
  }

  // Static card-holder form — POST store/card-holder takes a fixed field
  // set (the old dynamic customer_create_fields endpoint no longer exists).
  Widget _cardHolderForm(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          verticalSpace(Dimensions.heightSize * 0.8),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSize * 0.7,
              vertical: Dimensions.paddingSize * 0.7,
            ),
            decoration: _wiseCardDecoration,
            child: CardHolderFormFields(controller: controller),
          ),
          _customerCreateButtonWidget(context),
        ],
      ),
    );
  }

  // Card-holder summary with an edit action — the holder's details feed the
  // provider's card creation, so they must stay user-editable.
  Widget _cardHolderTile(BuildContext context) {
    return Obx(() {
      final holder = controller.cardHolder.value;
      return Container(
        margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 0.6),
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSize * 0.7,
          vertical: Dimensions.paddingSize * 0.35,
        ),
        decoration: _wiseCardDecoration,
        child: Row(
          children: [
            Icon(
              Icons.person_outline_rounded,
              color: Get.isDarkMode
                  ? CustomColor.brightGreenColor
                  : CustomColor.primaryLightColor,
              size: Dimensions.iconSizeDefault * 1.2,
            ),
            horizontalSpace(Dimensions.widthSize),
            Expanded(
              child: Column(
                crossAxisAlignment: crossStart,
                children: [
                  TitleHeading4Widget(
                    text: holder != null && holder.name.isNotEmpty
                        ? holder.name
                        : Strings.cardHolder,
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                  ),
                  if (holder != null && holder.email.isNotEmpty)
                    TitleHeading5Widget(
                      text: holder.email,
                      maxLines: 1,
                      color: Get.isDarkMode
                          ? CustomColor.primaryDarkTextColor
                              .withValues(alpha: 0.6)
                          : CustomColor.primaryLightTextColor
                              .withValues(alpha: 0.55),
                    ),
                ],
              ),
            ),
            // Soft circular chip — matches the icon-chip language used
            // across the app (drawer, referral actions).
            Material(
              color: Get.isDarkMode
                  ? CustomColor.whiteColor.withValues(alpha: 0.06)
                  : CustomColor.kDarkBlue,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  Get.toNamed(Routes.updateCustomerKycScreen);
                },
                child: Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSize * 0.45),
                  child: Icon(
                    Icons.edit_outlined,
                    color: Get.isDarkMode
                        ? CustomColor.brightGreenColor
                        : CustomColor.primaryLightColor,
                    size: Dimensions.iconSizeDefault * 0.95,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _chargeWidget(BuildContext context) {
    var userData = controller.strowalletCardModel.data.userWallet;
    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.marginSizeVertical * 0.4),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSize * 0.7,
        vertical: Dimensions.paddingSize * 0.4,
      ),
      decoration: _wiseCardDecoration,
      child: Column(
        crossAxisAlignment: crossStart,
        children: [
          CustomTitleHeadingWidget(
            text: Strings.reviewPayment,
            style: (Get.isDarkMode
                    ? CustomStyle.darkHeading4TextStyle
                    : CustomStyle.lightHeading4TextStyle)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          verticalSpace(Dimensions.heightSize * 0.3),
          Obx(
            () => _infoRow(
              Strings.totalCharge,
              "${controller.totalCharge.value} ${userData.first.currency.code}",
            ),
          ),
          _infoDivider(),
          Obx(
            () => _infoRow(
              Strings.totalPay,
              "${controller.totalPay.value} ${userData.first.currency.code}",
              emphasized: true,
            ),
          ),
        ],
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          top: Dimensions.paddingSize * 1.4,
          bottom: Dimensions.paddingSize * 4.8),
      child: Obx(
        () => controller.isBuyCardLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.confirm,
                onPressed: () {
                  Get.find<SetUpPinController>().showPinDialog(context,
                      onSuccess: () {
                    controller.buyCardProcess(context);
                  });
                },
              ),
      ),
    );
  }

  Container _customerCreateButtonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: Dimensions.paddingSize * 1.4,
        bottom: Dimensions.paddingSize * 4.8,
      ),
      child: Obx(
        () => controller.isCustomerCreateLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.submit,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    // On success the data refresh flips this screen into
                    // buy-card mode; on failure the form stays as-is.
                    controller.customerCreateProcess();
                  }
                },
              ),
      ),
    );
  }
}
