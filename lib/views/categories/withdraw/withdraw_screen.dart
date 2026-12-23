import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrpay/utils/responsive_layout.dart';
import 'package:qrpay/widgets/appbar/appbar_widget.dart';

import '../../../backend/utils/custom_loading_api.dart';
import '../../../controller/categories/withdraw_controller/withdraw_controller.dart';
import '../../../language/strings.dart';
import '../../../widgets/others/customInput_widget.dart/withdraw_keyboard_widget.dart';
import '../../set_up_pin/controller/set_up_pin_controller.dart';

class WithdrawScreen extends StatelessWidget {
  WithdrawScreen({super.key});

  final controller = Get.put(WithdrawController());

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileScaffold: Scaffold(
        appBar: const AppBarWidget(text: Strings.withdraw),
        body: Obx(
          () => controller.isLoading
              ? const CustomLoadingAPI()
              : _bodyWidget(context),
        ),
      ),
    );
  }

  // Return the keyboard widget directly — it already provides its own
  // scrollable ListView. Wrapping it in another ListView nests a scrollable
  // with unbounded height (child.hasSize assertion → blank screen).
  Widget _bodyWidget(BuildContext context) {
    return WithdrawKeyboardWidget(
          isLoading: controller.isInsertLoading.obs,
          buttonText: Strings.withdraw,
          onTap: () {
            debugPrint(controller.selectedCurrencyAlias.value);
            if (controller.amountTextController.text.isNotEmpty) {
               Get.find<SetUpPinController>().showPinDialog(context,
              onSuccess:
              () {
                if (controller.selectedCurrencyType.value
                    .contains("AUTOMATIC")) {
                  if (controller.selectedCurrencyAlias.value
                      .contains('flutterwave')) {
                    controller.automaticPaymentFlutterwaveInsertProcess();
                  }
                } else {
                  controller.manualPaymentGetGatewaysProcess();
                }
            });
            }
          },
        );
  }
}
