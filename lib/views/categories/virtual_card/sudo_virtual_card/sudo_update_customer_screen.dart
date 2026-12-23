import '../../../../backend/utils/custom_loading_api.dart';
import '../../../../controller/categories/virtual_card/sudo_virtual_card/sudo_update_customer_controller.dart';
import '../../../../utils/basic_screen_imports.dart';
import '../../../../widgets/appbar/appbar_widget.dart';

class SudoUpdateCustomerScreen extends StatelessWidget {
  SudoUpdateCustomerScreen({super.key});
  final controller = Get.put(SudoUpdateCustomerController());
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWidget(
        text: Strings.updateCustomer,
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
          children: [
            verticalSpace(Dimensions.heightSize),
            // Wise-style card wrapping the dynamic KYC field sections.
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
                children: [
                  ...controller.inputFields.map((element) {
                    return element;
                  }),
                ],
              ),
            ),
            verticalSpace(Dimensions.heightSize * 2),
            _buttonWidget(context),
            verticalSpace(Dimensions.heightSize * 2),
          ],
        ),
      ),
    );
  }

  Widget _buttonWidget(BuildContext context) {
    return Obx(
      () => controller.isConfirmLoading
          ? const CustomLoadingAPI()
          : PrimaryButton(
              title: Strings.submit,
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  controller.updateCustomerProcess().then((v) {
                    if (v != null) {
                      Get.close(1);
                    }
                  });
                }
              },
            ),
    );
  }
}
