import '../../../../backend/model/categories/virtual_card/strowallet_models/strowallet_details_controller.dart';
import '../../../../backend/model/common/common_success_model.dart';
import '../../../../backend/utils/custom_snackbar.dart';
import '../../../../backend/services/ strowallet_api_services.dart';
import '../../../../backend/services/api_services.dart';
import '../../../../utils/basic_screen_imports.dart';
import 'strowallelt_info_controller.dart';

class StrowalletCardDetailsController extends GetxController {
  RxBool isSelected = false.obs;
  RxBool isShowSensitive = false.obs;
  RxString cardPlan = "".obs;
  RxString cardCVC = "".obs;
  final strowalletController = Get.put(VirtualStrowalletCardController());
  @override
  void onInit() {
    getCardDetailsData();
    super.onInit();
  }

  ///>>>>>>>>>> get details data
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final _isCardStatusLoading = false.obs;
  bool get isCardStatusLoading => _isCardStatusLoading.value;
  // Card Details Method
  late StrowalletCardDetailsModel _stripeCardDetailsModel;
  StrowalletCardDetailsModel get cardDetailsModel => _stripeCardDetailsModel;

  /// The API's `status` is `true` while the card is ACTIVE — the
  /// "Freeze Card" switch must therefore show ON when status is false.
  bool get _isFrozen => _stripeCardDetailsModel.data.myCards.status != true;

  Future<StrowalletCardDetailsModel?> getCardDetailsData() async {
    _isLoading.value = true;
    update();

    StrowalletCardDetailsModel? result;
    await StrowalletApiServices.strowalletCardDetailsApi(
            strowalletController.strowalletCardId.value)
        .then((value) {
      // null = API failed (error snackbar already shown) — keep prior state.
      if (value == null) return;
      result = value;
      _stripeCardDetailsModel = value;
      isSelected.value = _isFrozen;

      update();
    }).catchError((onError) {
      log.e(onError);
      _isLoading.value = false;
      update();
    });

    _isLoading.value = false;
    update();
    return result;
  }

  ///>>>>>>>>>>>>> freeze / unfreeze (POST block / unblock)
  late CommonSuccessModel _cardStatusModel;
  CommonSuccessModel get cardStatusModel => _cardStatusModel;

  Future<CommonSuccessModel?> _cardStatusProcess({required bool freeze}) async {
    _isCardStatusLoading.value = true;
    update();
    Map<String, dynamic> inputBody = {
      'card_id': strowalletController.strowalletCardId.value,
    };
    CommonSuccessModel? result;
    // POST /block freezes the card, POST /unblock lifts the freeze
    // (the service methods carry legacy active/inactive names).
    final Future<CommonSuccessModel?> call = freeze
        ? StrowalletApiServices.strowalletpeActiveApi(body: inputBody)
        : StrowalletApiServices.strowalletInactiveApi(body: inputBody);
    await call.then((value) {
      if (value == null) {
        // Failed — snap the optimistically flipped switch back to the
        // card's real state.
        isSelected.value = _isFrozen;
        update();
        return;
      }
      result = value;
      _cardStatusModel = value;
      if (value.message.success.isNotEmpty) {
        CustomSnackBar.success(value.message.success.first);
      }
      update();
      getCardDetailsData();
    }).catchError((onError) {
      log.e(onError);
      isSelected.value = _isFrozen;
      _isCardStatusLoading.value = false;
      update();
    });

    _isCardStatusLoading.value = false;
    update();
    return result;
  }

  void _cardToggle() {
    // status == true means the card is active — freezing goes through
    // POST /block; a frozen card (status false) unfreezes via /unblock.
    _cardStatusProcess(freeze: !_isFrozen);
  }

  dynamic get cardToggle => _cardToggle();
}
