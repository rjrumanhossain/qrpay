import 'package:get/get.dart';


import '../../../../../backend/model/common/common_success_model.dart';
import '../../../../../backend/services/api_endpoint.dart';
import '../../../../../backend/utils/request_process.dart';
import '../model/card_details_model_cardyfie.dart';
import 'cardyfie_info_controller.dart';

class CardyfieDetailsController extends GetxController {
  RxBool isSelected = false.obs;
  RxBool isShowSensitive = false.obs;
  RxString cardPlan = "".obs;
  RxString cardCVC = "".obs;
  final cardyfieController = Get.put(VirtualCardyfieCardController());

  RxString isStatus = "ENABLED".obs;
  @override
  void onInit() {
    getCardDetailsData();
    super.onInit();
  }

  late CommonSuccessModel _cardActiveModel;
  CommonSuccessModel get cardActiveModel => _cardActiveModel;

  void cardToggle() {
    // Toggle the UI switch value
    isSelected.value = !isSelected.value;

    // Update the status string
    if (isSelected.value) {
      isStatus.value = "FREEZE";
    } else {
      isStatus.value = "ENABLED";
    }

    // Call the API
    cardFreezeUnFreezeApi();
  }

 

   /// Get Card Details Data
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late CardDetailsModelCardyfie _cardDetailsModelCardyfie;
  CardDetailsModelCardyfie get cardDetailsModelCardyfie =>
      _cardDetailsModelCardyfie;

  Future<CardDetailsModelCardyfie?> getCardDetailsData() async {
    return RequestProcess().request<CardDetailsModelCardyfie>(
      fromJson: CardDetailsModelCardyfie.fromJson,
      apiEndpoint:
          "${ApiEndpoint.cardyfieCardDetails}${cardyfieController.cardyfieCardUIId.value} ",

      isLoading: _isLoading,
      method: HttpMethod.GET,
      showSuccessMessage: false,
      showResult: true,
      onSuccess: (value) {
        _cardDetailsModelCardyfie = value!;
      },
    );
  }

  /// Card Freeze / Unfreeze Process
  final _isCardStatusLoading = false.obs;
  bool get isCardStatusLoading => _isCardStatusLoading.value;



  Future<CommonSuccessModel?> cardFreezeUnFreezeApi() async {
    Map<String, dynamic> inputBody = {
      'card_id': cardyfieController.cardyfieCardUIId.value,
      'status': isStatus.value,
    };

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.cardyfieFreezeUnfreeze,
      isLoading: _isCardStatusLoading,
      method: HttpMethod.POST,
      body: inputBody,
      showSuccessMessage: true,
      showResult: true,
      onSuccess: (value) {
        _cardActiveModel = value!;
        getCardDetailsData();
      },
    );
  }
}
