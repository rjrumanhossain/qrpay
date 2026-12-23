import 'package:flutter/services.dart';

import '../../../../../utils/basic_screen_imports.dart';
import '../../../backend/utils/custom_loading_api.dart';
import '../../../controller/categories/deposit/deposti_controller.dart';
import '../../../widgets/appbar/appbar_widget.dart';
import '../../../widgets/inputs/primary_text_input_widget.dart';

class ServiceAuthorizeGatewayScreen extends StatelessWidget {
  ServiceAuthorizeGatewayScreen({super.key});

  final passwordKey = GlobalKey<FormState>();
  final controller = Get.put(DepositController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(text: Strings.debitCardPayment),

      body: _bodyWidget(context),
    );
  }

  ListView _bodyWidget(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.marginSizeHorizontal * 0.9,
      ),
      physics: const BouncingScrollPhysics(),
      children: [_inputWidget(context), _buttonWidget(context)],
    );
  }

  Form _inputWidget(BuildContext context) {
    return Form(
      key: passwordKey,
      child: Column(
        children: [
          verticalSpace(Dimensions.heightSize * 2),

          PrimaryTextInputWidget(
            controller: controller.cardNumberController,
            hint: "0000 0000 0000 0000",
            showEnter: false,

            labelText: Strings.cardNumber,

            keyboardType: TextInputType.number,

            // color: CustomColor.whiteColor,
            formList: [
              FilteringTextInputFormatter.digitsOnly,
              CardNumberFormatter(),
            ],
          ),
          verticalSpace(Dimensions.heightSize),
          PrimaryTextInputWidget(
            showEnter: false,
            controller: controller.cardExpiryController,
            hint: "YY/MM",

            // color: CustomColor.whiteColor,
            labelText: Strings.expiryDate,
            keyboardType: TextInputType.number,
            formList: [
              FilteringTextInputFormatter.digitsOnly,
              ExpiryDateFormatter(),
            ],
          ),
          verticalSpace(Dimensions.heightSize),
          PrimaryTextInputWidget(
            showEnter: false,
            controller: controller.cardCVCController,
            hint: "123",

            // color: CustomColor.whiteColor,
            labelText: Strings.cvv,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Container _buttonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Dimensions.marginSizeVertical * 2),
      child: Obx(
        () => controller.isServiceAuthorizeConfirmLoading
            ? const CustomLoadingAPI()
            : PrimaryButton(
                onPressed: () {
                  if (passwordKey.currentState!.validate()) {
                    controller.addMoneyaAuthorizeConfirmProcess();
                  }
                },
                title: Strings.confirm,
              ),
      ),
    );
  }
}

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.length > 2) {
      text = "${text.substring(0, 2)}/${text.substring(2)}";
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final formatted = digitsOnly.replaceAllMapped(
      RegExp(r".{1,4}"),
      (match) => "${match.group(0)} ",
    );
    return TextEditingValue(
      text: formatted.trim(),
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
