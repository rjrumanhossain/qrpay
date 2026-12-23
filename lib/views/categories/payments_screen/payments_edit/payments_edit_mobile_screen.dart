import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../backend/model/payment_link/payment_edit_link_model.dart';
import '../../../../backend/model/payment_link/type_selection_drop_down.dart';
import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../controller/categories/payments/payments_edit_controller.dart';
import '../../../../controller/categories/payments/upload_image_controller/upload_image_controller.dart';
import '../../../../language/strings.dart';
import '../../../../utils/custom_color.dart';
import '../../../../utils/custom_style.dart';
import '../../../../utils/dimensions.dart';
import '../../../../utils/size.dart';
import '../../../../widgets/appbar/appbar_widget.dart';
import '../../../../widgets/buttons/primary_button.dart';
import '../../../../widgets/inputs/primary_input_filed.dart';
import '../../../../widgets/payment_link/custom_drop_down.dart';
import '../../../../widgets/payment_link/image_picker_sheet.dart';
import '../../../../widgets/payment_link/primary_input_widget.dart';
import '../../../../widgets/payment_link/upload_image_widget.dart';
import '../../../../widgets/text_labels/title_heading5_widget.dart';

class PaymentsEditScreenMobile extends StatelessWidget {
  PaymentsEditScreenMobile({super.key});

  final controller = Get.put(PaymentsEditController());
  final uploadImageController = Get.put(UploadImageController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // Default pop behavior: back returns to the payment log, not home.
    return Scaffold(
      appBar: AppBarWidget(
        text: Strings.paymentLinkEdit.tr,
      ),
      body: Obx(
        () => controller.isEditLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context),
      ),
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
        items: controller.typeSelectionList,
        onChanged: (value) {
          controller.typeSelection.value = value!.title;
        },
        isExpanded: true,
        hint: controller.typeSelection.value,
        padding: EdgeInsets.only(
          left: Dimensions.paddingHorizontalSize * 0.25,
        ),
        titleTextColor: CustomColor.primaryLightTextColor.withValues(alpha: .15),
        titleStyle: CustomStyle.darkHeading3TextStyle.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: Dimensions.headingTextSize3,
          color: CustomColor.primaryLightColor,
        ),
        title: Strings.selectType,
        dropDownColor: CustomColor.whiteColor,
        borderEnable: true,
        dropDownIconColor: CustomColor.primaryLightTextColor.withValues(alpha: 0.30),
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
        networkImage: controller.networkImage.value,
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

  PrimaryInputField _titleWidget(BuildContext context) {
    return PrimaryInputField(
      showBorderSide: true,
      controller: controller.titleController,
      hintText: Strings.nameOfCauseOrService.tr,
      label: Strings.title.tr,
    );
  }

  Padding _descriptionWidget(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.symmetric(vertical: Dimensions.paddingVerticalSize * 0.5),
      child: PrimaryInputWidget(
        controller: controller.descriptionController,
        hint: Strings.descriptionHint.tr,
        label: Strings.description.tr,
        isValidator: false,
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
      title: Strings.currency.tr,
      dropDownColor: CustomColor.whiteColor,
      borderEnable: true,
      dropDownIconColor: CustomColor.primaryLightTextColor.withValues(alpha: 0.30),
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
            color: CustomColor.primaryLightTextColor.withValues(alpha: .6),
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
                child: PrimaryInputField(
                  fillColor: CustomColor.whiteColor,
                  controller: controller.minimumAmountController,
                  hintText: '1.00',
                  label: Strings.minimumAmount.tr,
                  textInputType: TextInputType.number,
                  suffixIcon:
                      _customCurrencyWidget(controller.currencyCode.value),
                  isFilled: true,
                ),
              ),
              horizontalSpace(Dimensions.widthSize * 0.5),
              Expanded(
                child: PrimaryInputField(
                  fillColor: CustomColor.whiteColor,
                  controller: controller.maximumAmountController,
                  hintText: '100 0.00',
                  label: Strings.maximumAmount.tr,
                  textInputType: TextInputType.number,
                  isFilled: true,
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

  Padding _productsAndSubscriptionsTitleWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: Dimensions.paddingVerticalSize * 0.4,
      ),
      child: PrimaryInputField(
        showBorderSide: true,
        controller: controller.productsAndSubscriptionTitleController,
        hintText: Strings.enterYourProductName.tr,
        label: Strings.title.tr,
      ),
    );
  }

  Padding _productsAndSubscriptionsPriceWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: Dimensions.paddingVerticalSize * 0.5,
        bottom: Dimensions.paddingVerticalSize * 0.5,
      ),
      child: PrimaryInputField(
        showBorderSide: true,
        controller: controller.amountController,
        hintText: '0.00',
        label: Strings.amount,
        textInputType: TextInputType.number,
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
      child: PrimaryInputField(
        showBorderSide: true,
        controller: controller.quantityController,
        hintText: Strings.zero,
        label: Strings.quantity.tr,
        textInputType: TextInputType.number,
      ),
    );
  }

  Padding _createNewLinkButtonWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.marginSizeVertical,
      ),
      child: Obx(
        () => controller.isEditUpdateLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                title: Strings.updateLink,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    controller.imageController.isImagePathSet.value
                        ? controller.paymentLinkUpdateWithImageProcess()
                        : controller.paymentLinkUpdateWithOutImageProcess();
                  }
                },
              ),
      ),
    );
  }
}
