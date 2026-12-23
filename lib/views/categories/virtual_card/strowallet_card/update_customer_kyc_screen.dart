import 'package:qrpay/backend/utils/custom_loading_api.dart';
import 'package:qrpay/widgets/others/app_network_image.dart';

import '../../../../controller/categories/virtual_card/strowallet_card/update_customer_kyc_controller.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/appbar/appbar_widget.dart';
import 'card_holder_form_widget.dart';

class UpdateCustomerKycScreen extends StatelessWidget {
  UpdateCustomerKycScreen({super.key});
  final controller = Get.put(UpdateCustomerKycController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(
        text: Strings.updateCustomerKyc,
      ),
      body: Obx(
        () => controller.isLoading
            ? const CustomLoadingAPI()
            : _bodyWidget(context),
      ),
    );
  }

  Padding _bodyWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingHorizontalSize,
      ),
      child: Form(
        key: formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            verticalSpace(Dimensions.heightSize),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSize * 0.7,
                vertical: Dimensions.paddingSize * 0.7,
              ),
              decoration: BoxDecoration(
                color: Get.isDarkMode
                    ? CustomColor.primaryBGDarkColor
                    : CustomColor.whiteColor,
                borderRadius: BorderRadius.circular(Dimensions.radius * 1.6),
                border: Border.all(
                  color: Get.isDarkMode
                      ? CustomColor.whiteColor.withValues(alpha: 0.08)
                      : CustomColor.borderLightColor,
                ),
              ),
              child: Column(
                crossAxisAlignment: crossStart,
                children: [
                  // Full card-holder field set, prefilled from the stored
                  // holder — everything is editable.
                  CardHolderFormFields(controller: controller.controller),
                  verticalSpace(Dimensions.marginSizeVertical * 0.7),
                  _currentImagesWidget(context),
                ],
              ),
            ),
            verticalSpace(Dimensions.heightSize * 2),
            Obx(
              () => controller.isConfirmLoading
                  ? const CustomLoadingAPI()
                  : PrimaryButton(
                      title: Strings.submit,
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          controller.updateCardHolder().then(
                            (v) {
                              if (v != null) Get.close(1);
                            },
                          );
                        }
                      },
                    ),
            ),
            verticalSpace(Dimensions.heightSize * 2),
          ],
        ),
      ),
    );
  }

  // Previews of the currently stored id/face images.
  Row _currentImagesWidget(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: crossStart,
            children: [
              const TitleHeading4Widget(
                text: Strings.idImage,
              ),
              verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
              Obx(
                () => ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  child: AppNetworkImage(
                    url: controller.idImage.value,
                    height: Dimensions.heightSize * 8,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
        horizontalSpace(Dimensions.widthSize * 1.3),
        Expanded(
          child: Column(
            crossAxisAlignment: crossStart,
            children: [
              const TitleHeading4Widget(
                text: Strings.faceImage,
              ),
              verticalSpace(Dimensions.marginBetweenInputTitleAndBox),
              Obx(
                () => ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  child: AppNetworkImage(
                    url: controller.userPhoto.value,
                    height: Dimensions.heightSize * 8,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
