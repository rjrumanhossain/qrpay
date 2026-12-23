import 'package:get/get.dart';

import '../../../../../backend/services/api_endpoint.dart';
import '../../../../../backend/utils/request_process.dart';
import '../model/card_transaction_model_cardyfie.dart';
import 'cardyfie_info_controller.dart';

class CardyfieTransactionLogController extends GetxController {
  final controller = Get.put(VirtualCardyfieCardController());

  @override
  void onInit() {
    getCardTransactionHistory();
    super.onInit();
  }

  ////// Card Transaction History
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  late CardTransactionModelCardyfie _cardTransactionModelCardyfie;
  CardTransactionModelCardyfie get cardTransactionModelCardyfie =>
      _cardTransactionModelCardyfie;

  Future<CardTransactionModelCardyfie?> getCardTransactionHistory() async {
    return RequestProcess().request<CardTransactionModelCardyfie>(
      fromJson: CardTransactionModelCardyfie.fromJson,
      apiEndpoint:
          "${ApiEndpoint.cardyfieTransactionCard}${controller.cardyfieCardUIId.value} ",
      method: HttpMethod.GET,
      isLoading: _isLoading,
      onSuccess: (value) {
        _cardTransactionModelCardyfie = value!;
        update();
      },
    );
  }
}
