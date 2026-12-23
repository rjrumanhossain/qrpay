import '../../../../backend/model/common/common_success_model.dart';
import '../../../../backend/services/api_endpoint.dart';
import '../../../../backend/utils/request_process.dart';
import '../../../../utils/basic_screen_imports.dart';
import 'strowallelt_info_controller.dart';

class StrowalletWithdrawFundController extends GetxController {
  final amountTextController = TextEditingController();
  List<String> totalAmount = [];

  final controller = Get.put(VirtualStrowalletCardController());

  @override
  void dispose() {
    amountTextController.dispose();

    super.dispose();
  }

  /// Card Withdraw Process
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late CommonSuccessModel _withdrawModel;
  CommonSuccessModel get withdrawModel => _withdrawModel;

  Future<CommonSuccessModel?> cardWithdrawProcess(BuildContext context) async {
    final data = controller.strowalletCardModel.data;
    Map<String, dynamic> inputBody = {
      'card_id': controller.strowalletCardId.value,
      'withdraw_amount': amountTextController.text.trim(),
      'currency': data.userWallet.isNotEmpty
          ? data.userWallet.first.currency.code
          : data.baseCurr,
      'from_currency': data.baseCurr,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.strowalletCardWithdrawURL,
      isLoading: _isLoading,
      method: HttpMethod.POST,
      body: inputBody,
      showSuccessMessage: true,
      showResult: true,
      onSuccess: (value) {
        _withdrawModel = value!;

        controller.getStrowalletCardInfo();
        Get.back();
      },
    );
  }

  RxString selectItem = ''.obs;
  List<String> keyboardItemList = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '.',
    '0',
    '<',
  ];

  InkWell inputItem(int index) {
    return InkWell(
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      onLongPress: () {
        if (index == 11) {
          if (totalAmount.isNotEmpty) {
            totalAmount.clear();
            amountTextController.text = totalAmount.join('');
          } else {
            return;
          }
        }
      },
      onTap: () {
        if (index == 11) {
          if (totalAmount.isNotEmpty) {
            totalAmount.removeLast();
            amountTextController.text = totalAmount.join('');
          } else {
            return;
          }
        } else {
          if (totalAmount.contains('.') && index == 9) {
            return;
          } else {
            totalAmount.add(keyboardItemList[index]);
            amountTextController.text = totalAmount.join('');
            debugPrint(totalAmount.join(''));
          }
        }
      },
      child: Center(
        child: CustomTitleHeadingWidget(
          text: keyboardItemList[index],
          style: Get.isDarkMode
              ? CustomStyle.lightHeading2TextStyle.copyWith(
                  fontSize: Dimensions.headingTextSize3 * 2,
                )
              : CustomStyle.darkHeading2TextStyle.copyWith(
                  color: CustomColor.primaryTextColor,
                  fontSize: Dimensions.headingTextSize3 * 2,
                ),
        ),
      ),
    );
  }
}
