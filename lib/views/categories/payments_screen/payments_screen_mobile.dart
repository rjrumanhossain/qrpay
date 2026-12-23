import '../../../../utils/basic_screen_imports.dart';
import '../../../backend/model/payment_link/payment_link_model.dart';
import '../../../backend/model/payment_link/type_selection_drop_down.dart';
import '../../../backend/utils/custom_loading_api.dart';
import '../../../controller/categories/payments/payments_controller.dart';
import '../../../controller/categories/payments/upload_image_controller/upload_image_controller.dart';
import '../../../widgets/appbar/appbar_widget.dart';
import '../../../widgets/payment_link/custom_drop_down.dart';
import '../../../widgets/payment_link/image_picker_sheet.dart';
import '../../../widgets/payment_link/upload_image_widget.dart';
import '../../../widgets/shimmer/app_shimmer.dart';
import '../../../widgets/text_labels/title_heading5_widget.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';

class PaymentsScreenMobile extends StatelessWidget {
  PaymentsScreenMobile({super.key});

  final controller = Get.put(PaymentsController());
  final uploadImageController = Get.put(UploadImageController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // Default pop behavior: back (appbar or system) returns to the screen
    // that opened Create Link (normally the payment log), not to home.
    return Scaffold(
      appBar: const AppBarWidget(
        text: Strings.createLink,
      ),
      body: Obx(() => controller.isLoading
          ? const ShimmerLoadingList()
          : _bodyWidget(context)),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding:
          EdgeInsets.symmetric(horizontal: Dimensions.paddingHorizontalSize),
      physics: const BouncingScrollPhysics(),
      children: [
        _typeSelectionDropdownWidget(context),
        _customerChooseWidget(context),
        _productsAndSubscriptionsWidget(context),
        _createNewLinkButtonWidget(context),
      ],
    );
  }

  Obx _customerChooseWidget(BuildContext context) {
    return Obx(() {
      return Visibility(
        visible: controller.typeSelection.value == Strings.customerChoose.tr,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _optionalImageUploadWidget(context),
                _titleWidget(context),
                _descriptionWidget(context),
                _currencyDropdownWidget(context),
                _setLimitCheckBoxWidget(context),
                _amountLimitInputWidget(context),
              ],
            ),
          ),
        ),
      );
    });
  }

  Padding _typeSelectionDropdownWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.paddingVerticalSize * 0.5),
      child: CustomDropDown<TypeSelectionModel>(
        margin: EdgeInsets.only(
          right: Dimensions.paddingVerticalSize * 0.5,
        ),
        items: controller.typeSelectionList,
        onChanged: (value) {
          controller.typeSelection.value = value!.title;
        },
        isExpanded: true,
        hint: controller.typeSelection.value,
        padding: EdgeInsets.only(
          left: Dimensions.paddingHorizontalSize * 0.25,
        ),
        titleTextColor: CustomColor.primaryTextColor.withValues(alpha: .15),
        titleStyle: CustomStyle.darkHeading3TextStyle.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: Dimensions.headingTextSize3,
          color: CustomColor.primaryTextColor,
        ),
        title: Strings.selectType,
      ),
    );
  }

  Obx _optionalImageUploadWidget(BuildContext context) {
    return Obx(
      () => UploadImageWidget(
        isImagePathSet: uploadImageController.isImagePathSet.value,
        imagePath: uploadImageController.userImagePath.value,
        onImagePick: () {
          _showImagePickerBottomSheet(context);
        },
        title: Strings.uploadImage.tr,
        partName: Strings.image.tr,
        isVisible: true,
        defaultImage: controller.defaultImage.value,
        networkImage: '',
      ),
    );
  }

  void _showImagePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          width: double.infinity,
          child: ImagePickerSheet(
            fromCamera: () {
              Get.back();
              uploadImageController.chooseImageFromCamera();
            },
            fromGallery: () {
              Get.back();
              uploadImageController.chooseImageFromGallery();
            },
          ),
        );
      },
    );
  }

  PrimaryInputWidget _titleWidget(BuildContext context) {
    return PrimaryInputWidget(
      controller: controller.titleController,
      hint: Strings.nameOfCauseOrService.tr,
      label: Strings.title.tr,
    );
  }

  Padding _descriptionWidget(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.symmetric(vertical: Dimensions.paddingVerticalSize * 0.5),
      child: PrimaryInputWidget(
        isValidator: false,
        controller: controller.descriptionController,
        hint: Strings.descriptionHint.tr,
        label: Strings.description.tr,
        optionalLabel: " (${Strings.optional.tr})",
        maxLines: 5,
      ),
    );
  }

  CustomDropDown<CurrencyDatum> _currencyDropdownWidget(BuildContext context) {
    return CustomDropDown<CurrencyDatum>(
      items: controller.currencyList,
      hint: controller.currencySelection.value,
      onChanged: (value) {
        controller.currencySelection.value = value!.currencyName;
        controller.currencyName.value = value.currencyName;
        controller.currencyCode.value = value.currencyCode;
        controller.currencySymbol.value = value.currencySymbol;
        controller.currencyCountry.value = value.country;
      },
      isExpanded: true,
      padding: EdgeInsets.only(
        left: Dimensions.paddingHorizontalSize * 0.25,
      ),
      titleTextColor: CustomColor.primaryLightTextColor.withValues(alpha: .30),
      titleStyle: CustomStyle.darkHeading3TextStyle.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.headingTextSize3,
        color: CustomColor.primaryLightColor,
      ),
      margin: EdgeInsets.only(
        right: Dimensions.paddingVerticalSize * 0.5,
      ),
      title: Strings.currency.tr,
    );
  }

  Container _setLimitCheckBoxWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.heightSize * 0.66),
      child: Row(
        children: [
          Obx(
            () => SizedBox(
              height: 20.0.h,
              width: 20.0.w,
              child: Checkbox(
                value: controller.setLimit.value,
                onChanged: (value) {
                  controller.setLimit.value = value!;
                },
                activeColor: CustomColor.primaryLightColor,
                checkColor:
                    controller.setLimit.value ? CustomColor.whiteColor : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radius * 0.3),
                ),
                side: BorderSide(
                  color: Get.isDarkMode
                      ? CustomColor.primaryDarkTextColor.withValues(alpha: 0.50)
                      : CustomColor.primaryLightTextColor.withValues(alpha: 0.50),
                ),
              ),
            ),
          ),
          horizontalSpace(Dimensions.widthSize * 0.4),
          TitleHeading5Widget(
            text: Strings.setLimit,
            fontWeight: FontWeight.w500,
            color: Get.isDarkMode
                ? CustomColor.primaryDarkTextColor
                : CustomColor.primaryLightTextColor.withValues(alpha: .6),
          ),
        ],
      ),
    );
  }

  Obx _amountLimitInputWidget(BuildContext context) {
    return Obx(
      () => Visibility(
        visible: controller.setLimit.value,
        child: Padding(
          padding: EdgeInsets.only(
            top: Dimensions.paddingVerticalSize * 0.5,
            bottom: Dimensions.paddingVerticalSize * 0.5,
          ),
          child: Row(
            children: [
              Expanded(
                child: PrimaryInputWidget(
                  controller: controller.minimumAmountController,
                  hint: '0.00',
                  label: Strings.minimumAmount.tr,
                  keyboardType: TextInputType.number,
                  suffixIcon:
                      _customCurrencyWidget(controller.currencyCode.value),
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 0.5),
              Expanded(
                child: PrimaryInputWidget(
                  controller: controller.maximumAmountController,
                  hint: '0.0',
                  label: Strings.maximumAmount.tr,
                  keyboardType: TextInputType.number,
                  suffixIcon:
                      _customCurrencyWidget(controller.currencyCode.value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Soft-green currency chip (matches the Add Money currency pill).
  // No `alignment` here: an aligned Container expands to the suffixIcon's
  // max constraints and would cover the whole field, blocking input.
  Widget _customCurrencyWidget(currency) {
    return Container(
      margin: EdgeInsets.all(Dimensions.heightSize * 0.55),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.widthSize * 1.1,
        vertical: Dimensions.heightSize * 0.35,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radius * 3),
        color: CustomColor.kDarkBlue,
      ),
      child: Text(
        currency,
        style: CustomStyle.darkHeading4TextStyle.copyWith(
            fontWeight: FontWeight.w700, color: CustomColor.primaryLightColor),
      ),
    );
  }

  Obx _productsAndSubscriptionsWidget(BuildContext context) {
    return Obx(
      () => Visibility(
        visible: controller.typeSelection.value ==
            Strings.productsOrSubscriptions.tr,
        child: Form(
          key: formKey,
          child: Column(
            children: [
              _productsAndSubscriptionsTitleWidget(context),
              _currencyDropdownWidget(context),
              _productsAndSubscriptionsPriceWidget(context),
              _quantityWidget(context),
            ],
          ),
        ),
      ),
    );
  }

  PrimaryInputWidget _productsAndSubscriptionsTitleWidget(BuildContext context) {
    return PrimaryInputWidget(
      controller: controller.productsAndSubscriptionTitleController,
      hint: Strings.enterYourProductName.tr,
      label: Strings.title.tr,
    );
  }

  Padding _productsAndSubscriptionsPriceWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: Dimensions.paddingVerticalSize * 0.5,
        bottom: Dimensions.paddingVerticalSize * 0.5,
      ),
      child: PrimaryInputWidget(
        controller: controller.amountController,
        hint: '0.00',
        label: Strings.amount,
        keyboardType: TextInputType.number,
        suffixIcon: _customCurrencyWidget(controller.currencyCode.value),
      ),
    );
  }

  Padding _quantityWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: Dimensions.paddingVerticalSize * 0.5,
        bottom: Dimensions.paddingVerticalSize * 0.5,
      ),
      child: PrimaryInputWidget(
        controller: controller.quantityController,
        hint: Strings.zero,
        label: Strings.quantity.tr,
        keyboardType: TextInputType.number,
      ),
    );
  }

  Padding _createNewLinkButtonWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.marginSizeVertical,
      ),
      child: Obx(
        () => controller.isUpdateLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.createNewLink.tr,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                      Get.find<SetUpPinController>().showPinDialog(context,
                        onSuccess: () {
                      controller.onCreateNewLink();
                    });
                  }
                },
              ),
      ),
    );
  }
}
